# Fenix 8 Solar MIP Development Guide

This document serves as the foundational mandate for the development and maintenance of the Fenix 8 47mm Solar MIP (260x260) watch face. 

## 1. Hardware-Specific Constraints (Critical)

The Fenix 8 Solar hardware utilizes a Memory-In-Pixel (MIP) display with a specific graphics driver that exhibits unique behaviors and bugs.

### The "Orange Circle" Rendering Bug (Historical Note)
Directly calling `dc.drawArc()` with large spans or crossing the 0/360-degree boundary was previously reported to trigger a hardware driver failure that renders a muddy "orange circle" artifact. **Per user request, the complex `drawSafeArc` segmentation logic has been removed in favor of direct API calls.**
- **Anti-Aliasing Management:** 
    - **Main DC:** Shape primitives (arcs, circles, lines) must be drawn with `dc.setAntiAlias(false)`. However, **Vector Fonts** MUST use `dc.setAntiAlias(true)` on the Main DC to ensure smooth edges at large scales (180px).
    - **Buffer DC:** Do NOT call `setAntiAlias()` on paletted `BufferedBitmap` objects; these buffers do not support anti-aliasing and will throw an unhandled exception.
- **Rendering Strategy for Text:** To prevent "biting" and jagged edges, large vector fonts (Time display) MUST be rendered to the **Main DC** using `COLOR_TRANSPARENT`. Do not attempt to render large vector fonts into paletted buffers as they lose transparency support and anti-aliasing.

### UI Layering & "Biting"
The display palette is limited. To prevent UI elements (like the Clock) from "biting" into or overwriting the side arcs:
- **Transparency:** All text and icons MUST use `$.Toybox.Graphics.COLOR_TRANSPARENT` as the background color. 
- **Anti-Aliasing for Text:** Anti-aliasing should be enabled **only** during font rendering to ensure smooth text, then immediately disabled for the next frame's shapes.
- **Palette Integrity:** When using a paletted `BufferedBitmap`, all colors returned by rendering logic (e.g., `FaceLogic.COLOR_CYAN`, `FaceLogic.COLOR_RED`) MUST be present in the palette. Missing colors will be mapped by the hardware driver to the "nearest" match, which can cause elements to appear gray or invisible.

## 2. Rendering Strategy & Optimization

### Reactive Data Model & Smart Redraw
The watch face utilizes the **Toybox.Complications** API for primary data streams (Steps, Battery widget/refresh signal, Heart Rate, Weather Temperature, Weather Condition) and `System.getSystemStats()` (`battery` and `batteryInDays`) for battery percentage fill and remaining battery life in days (displayed as e.g. `[battery] 3d` / `[battery] 5d` opposite the left-aligned `[heart] HR`). The bottom weather string combines temperature and the exact English condition description generated from the Connect IQ SDK documentation via `scripts/generate_weather.sh` into pre-split `$.WeatherGenerated.CONDITION_LINE1` and `$.WeatherGenerated.CONDITION_LINE2` arrays (computed at generation time using device `FONT_SMALL` TTF metrics and `$.LayoutGenerated` chord widths), always rendered in `FONT_SMALL` (matching HR and Battery) with zero runtime weather width measurement or string splitting, and a safe `Weather.getCurrentConditions()` fallback.
- **Complications Subscription Model (Intentional Design):** Following Garmin's official Connect IQ SDK `ConfigurableWatchFace` sample, complication subscriptions (`Complications.subscribeToUpdates` + `registerComplicationChangeCallback`) are registered **once at startup** and kept active across sleep/wake transitions. Do **not** unsubscribe/resubscribe in `onEnterSleep()` / `onExitSleep()` — the OS natively manages low-power update delivery, and missed `onEnterSleep()` transitions (when notifications steal focus) can leave sleep-toggled subscriptions out of sync.
- **Reactive Static Buffer Refresh:** To maximize battery life, the full 360° clockwise outer Steps ring (starting at 12 o'clock / `90°` via `dc.drawArc()` for partial spans and `dc.drawCircle()` at 100%) and the heart icon (sized to match the battery glyph) are pre-rendered into a 2-bit static buffer (`COLOR_BLACK`, `COLOR_RED`, `COLOR_CYAN`). This buffer is updated reactively via `needsBackgroundRedraw` only when quantized integer sweep degrees change or the buffer is re-initialized.
- **Dynamic Battery Glyph & Precomputed UI State:** The vertical battery glyph (white outline + top nub, bottom-up fill using `COLOR_RED` strictly under 20% and `COLOR_GREEN` at 20% and above) sits to the left of the battery-days text and is rendered directly on the Main DC in `renderDynamicUI()` with anti-aliasing disabled, avoiding static buffer palette expansion and unnecessary buffer redraws on battery changes. `batteryFillH`, `batteryColor`, `weatherLine1`, and `weatherLine2` are precomputed on data changes so the 1 Hz render loop avoids redundant float math, width queries, and string allocations.
- **OS-Driven Redraws & Lightweight Wake Sync:** Sensor updates received via `onComplicationChanged` update cached internal state without calling `WatchUi.requestUpdate()`, relying on the OS's built-in 1 Hz redraw cadence when awake and 1-minute cadence when asleep. `onExitSleep` calls `refreshOnWake()` — refreshing `System.getSystemStats()`, checking `stepGoal` once per calendar day, and running the `Weather.getCurrentConditions()` fallback at most every 15 minutes **only** when `idWeatherCond` is unavailable (no redundant polling of already-subscribed complications) — and triggers an immediate `WatchUi.requestUpdate()`.

### Huge Vector Typography & Caching
To achieve a bold, screen-filling time display that exceeds standard font limits:
- **Vector Fonts:** The time is rendered using `Graphics.getVectorFont` (RobotoCondensedBold) at **180px**.
- **Custom Tracking (Kerning):** Character spacing is manually tightened using a custom rendering loop (e.g., **-14px** tracking via `$.LayoutGenerated.TIME_TRACKING`).
- **Width Caching (Performance):** Vector font width calculations are computationally expensive. Individual digit widths are lazily cached in a 10-element array (`_digitWidths[0..9]`, reset only when the vector font loads in `onLayout`) alongside static `FaceLogic.DIGIT_STRINGS`, using zero-allocation `lastHour`/`lastMin` integer comparisons to minimize per-frame and per-minute overhead.

### Sleep Mode Architecture
Because Connect IQ lacks API access to retrieve scheduled alarm times, night-time sleep mode is delegated directly to the native Garmin Sleep Mode watch face.
- The custom watch face operates exclusively as an always-on, high-contrast daytime watch face.
- DND update suppression, visual dimming, and complication hiding have been deprecated.

## 3. Automation & Spatial Math

The project uses a comprehensive `Makefile` to orchestrate the complex build and generation pipeline.

### UI Generation & Static Layout
To maintain peak performance, all UI layout constants MUST be managed via `scripts/generate_layout.sh`, and exact SDK weather condition descriptions are generated into `source/weatherGenerated.mc` via `scripts/generate_weather.sh` (committed for reproducible offline CI builds).
- **Zero Runtime Math:** Source code (`source/`) MUST NOT perform layout-related arithmetic. This includes character tracking, icon dimensions, heart lobe centers, and touch hitboxes (`TOUCH_HR_X1`, `TOUCH_HR_X2`, `TOUCH_HR_Y1`, `TOUCH_HR_Y2`, `TOUCH_BATT_X1`, `TOUCH_BATT_X2`, `TOUCH_BATT_Y1`, `TOUCH_BATT_Y2`, `TOUCH_TEMP_X1`, `TOUCH_TEMP_X2`, `TOUCH_TEMP_Y1`, `TOUCH_TEMP_Y2`). All such values must be consumed as pre-calculated constants from `$.LayoutGenerated`.
- **Software Math Only:** The script must perform all geometric and trigonometric calculations using tools (e.g., `awk`). 
- **No Magic Comments:** Never use manual calculations in comments to derive numbers. Every value must be programmatically derived from core display metrics or documented font heights.

## 4. Coding Standards

All contributions must strictly adhere to the [official Garmin Monkey C Coding Conventions](https://developer.garmin.com/connect-iq/monkey-c/coding-conventions/).

### Key Requirements:
- **Naming:** `CamelCase` for Classes/Modules, `camelCase` for functions and public members, and `_underscoreCamelCase` for private member variables.
- **Architecture:** Always call the superclass `initialize()` method on the first line of any `initialize` function.
- **Formatting:** Use 4-space indentation and same-line opening braces.
- **Structure:** Maintain a strict "one class per file" policy.

## 5. Debug & Alignment

The project maintains a professional-grade **Alignment Overlay** to verify geometric precision.
- **Toggle:** Controlled via the `debug_on` / `debug_off` annotations in `monkey.jungle` and `debug.jungle`.
- **Visibility:** Uses high-contrast `COLOR_RED` for crosshairs and **green bounding boxes** for character-level alignment. 
- **Sync:** The debug bounding boxes for the "Huge" digits must be derived using the same cached width logic as the visual output to ensure absolute parity.

## 6. Quality Assurance

- **Test-Driven Development (TDD):** All code changes (features, bug fixes, and refactors) MUST follow strict **Red → Green** TDD: write or update unit tests in `source/faceTests.mc` first, run `make test` to confirm the new test fails on the existing code, then implement the change and verify `make test` passes alongside zero-warning `make debug`, `make debug-align`, and `make release` builds. For generator or script rewrites, capture a baseline output beforehand and diff the results to verify parity.
- **Unit Tests:** `source/faceTests.mc` contains geometric validation, reactive logic, and palette integrity tests. 
    - **`testAlwaysOnStaticUI`**: Verifies the unclipped full/partial outer steps ring, heart icon rendering, and zero `setAntiAlias()` calls on the static buffer path.
    - **`testRingArcClamping`**: Verifies full-circle `drawCircle()` at `>= 1.0`, clockwise sweep math from `90°` (12 o'clock), and 1° truncation boundary skipping to prevent `start == end` artifacts.
    - **`testStepRatio`**: Validates step and battery ratio math, battery fill height scaling, float-in-thousands steps normalization, and `getArcSweepDegrees()` quantization.
    - **`testBatteryColorLogic`**: Verifies battery glyph fill color is `COLOR_RED` strictly under 20% and `COLOR_GREEN` at 20% and above.
    - **`testPaletteCompleteness`**: Ensures all colors rendered into the static buffer (including **Cyan** and **Red**) are explicitly defined in the 2-bit palette.
    - **`testTouchTargets`**: Validates pre-calculated bounding coordinates for HR, Battery, and Temperature touch hitboxes.
- **Memory Profiling:**
    - **`make heap-check`**: Runs the debug PRG in the simulator. Aim to keep the watch face under **96KB** for maximum compatibility.
- **Target Verification:** Always validate changes on the actual `fenix8solar47mm` hardware. Drivers differ significantly even between 260x260 models.
