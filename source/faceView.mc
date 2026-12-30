//
// faceView.mc
// Specialized Watch Face View for Fenix 8 Solar 47mm (MIP)
//

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class FaceView extends WatchUi.WatchFace {

    public var lastHour as Number = -1;
    public var lastMin as Number = -1;
    public var timeWidths as Array<Number> = [0, 0, 0, 0] as Array<Number>;
    public var timeCharX as Array<Number> = [0, 0, 0, 0] as Array<Number>;
    public var timeCharStrings as Array<String> = ["", "", "", ""] as Array<String>;
    private var _digitWidths as Array<Number> = [-1, -1, -1, -1, -1, -1, -1, -1, -1, -1] as Array<Number>;

    // Data Controller
    public var data as FaceComplications;

    // Static Background Buffer (Steps ring and heart icon)
    public var staticBuffer as Graphics.BufferedBitmapReference? = null;
    private var _timeFont as Graphics.FontDefinition or Graphics.VectorFont = Graphics.FONT_NUMBER_THAI_HOT;

    function initialize() {
        WatchFace.initialize();
        data = new FaceComplications();
    }

    //
    // Set up UI component dimensions and initial data
    //
    function onLayout(dc as Graphics.Dc) as Void {
        try {
            var vectorFont = Graphics.getVectorFont({
                :face => "RobotoCondensedBold",
                :size => LayoutGenerated.HUGE_FONT_SIZE
            });
            if (vectorFont != null) {
                _timeFont = vectorFont;
                lastHour = -1;
                lastMin = -1;
                for (var i = 0; i < _digitWidths.size(); i++) {
                    _digitWidths[i] = -1;
                }
            }
        } catch (e) {}

        initializeStaticBuffer();
        logMemoryStats();
    }

    (:debug)
    private function logMemoryStats() as Void {
        var stats = System.getSystemStats();
        System.println("Heap: " + stats.usedMemory + " / " + stats.totalMemory + " bytes");
    }

    (:release)
    private function logMemoryStats() as Void {}

    //
    // Acquire or initialize the off-screen buffer for static elements
    //
    public function initializeStaticBuffer() as Graphics.BufferedBitmap? {
        var existing = (staticBuffer != null) ? staticBuffer.get() : null;
        if (existing instanceof Graphics.BufferedBitmap) {
            return existing;
        }

        try {
            staticBuffer = Graphics.createBufferedBitmap({
                :width => LayoutGenerated.WIDTH,
                :height => LayoutGenerated.HEIGHT,
                :palette => FaceLogic.getRequiredPalette()
            });
            data.needsBackgroundRedraw = true;

            var created = (staticBuffer != null) ? staticBuffer.get() : null;
            return (created instanceof Graphics.BufferedBitmap) ? created : null;
        } catch (e) {
            staticBuffer = null;
            data.needsBackgroundRedraw = true;
            return null;
        }
    }

    //
    // Main Rendering Loop
    //
    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setAntiAlias(false);
        dc.clearClip();

        var buffer = initializeStaticBuffer();
        if (buffer != null) {
            if (data.needsBackgroundRedraw || !buffer.isCached()) {
                renderStatic(buffer.getDc());
                data.needsBackgroundRedraw = false;
            }
            dc.drawBitmap(0, 0, buffer);
        } else {
            renderStatic(dc);
        }

        var clockTime = System.getClockTime();
        renderDynamicUI(dc, clockTime.hour, clockTime.min);
        drawDebugOverlay(dc);
    }

    public function renderStatic(dc as Graphics.Dc) as Void {
        // Use fillRectangle for a more robust clear on MIP drivers
        dc.setColor(FaceLogic.COLOR_BLACK, FaceLogic.COLOR_BLACK);
        dc.fillRectangle(0, 0, LayoutGenerated.WIDTH, LayoutGenerated.HEIGHT);

        FaceRenderer.drawRingArc(
            dc,
            LayoutGenerated.RING_STEPS_R,
            data.stepRatio,
            FaceLogic.COLOR_CYAN
        );
        FaceRenderer.drawHeartIcon(dc, FaceLogic.COLOR_RED);
    }

    private function updateTimeMetrics(dc as Graphics.Dc, hour as Number, min as Number) as Void {
        lastHour = hour;
        lastMin = min;
        var digits = [hour / 10, hour % 10, min / 10, min % 10];

        var totalW = 0;
        for (var i = 0; i < 4; i++) {
            var d = digits[i];
            var charStr = FaceLogic.DIGIT_STRINGS[d];
            timeCharStrings[i] = charStr;
            var w = _digitWidths[d];
            if (w < 0) {
                w = dc.getTextWidthInPixels(charStr, _timeFont);
                _digitWidths[d] = w;
            }
            timeWidths[i] = w;
            totalW += w;
            if (i < 3) { totalW += LayoutGenerated.TIME_TRACKING; }
        }
        var curX = LayoutGenerated.CX - (totalW / 2);
        for (var i = 0; i < 4; i++) {
            timeCharX[i] = curX;
            curX += timeWidths[i] + LayoutGenerated.TIME_TRACKING;
        }
    }

    public function renderDynamicUI(dc as Graphics.Dc, hour as Number, min as Number) as Void {
        dc.setAntiAlias(true);

        if (hour != lastHour || min != lastMin) {
            updateTimeMetrics(dc, hour, min);
        }

        FaceRenderer.drawCachedTightText(dc, _timeFont, timeCharStrings, timeCharX);
        dc.setAntiAlias(false);

        dc.setColor(FaceLogic.COLOR_WHITE, Graphics.COLOR_TRANSPARENT);
        dc.drawText(LayoutGenerated.HR_TEXT_X, LayoutGenerated.Y_HR, Graphics.FONT_SMALL, data.hrStr, Graphics.TEXT_JUSTIFY_LEFT);
        dc.drawText(LayoutGenerated.BATT_TEXT_X, LayoutGenerated.Y_HR, Graphics.FONT_SMALL, data.battStr, Graphics.TEXT_JUSTIFY_LEFT);
        if (data.weatherLine2.length() == 0) {
            dc.drawText(LayoutGenerated.CX, LayoutGenerated.Y_WEATHER, Graphics.FONT_SMALL, data.weatherLine1, Graphics.TEXT_JUSTIFY_CENTER);
        } else {
            dc.drawText(LayoutGenerated.CX, LayoutGenerated.Y_WEATHER_LINE1, Graphics.FONT_SMALL, data.weatherLine1, Graphics.TEXT_JUSTIFY_CENTER);
            dc.drawText(LayoutGenerated.CX, LayoutGenerated.Y_WEATHER_LINE2, Graphics.FONT_SMALL, data.weatherLine2, Graphics.TEXT_JUSTIFY_CENTER);
        }
        FaceRenderer.drawBatteryIcon(dc, data.batteryFillH, data.batteryColor);
    }

    (:debug_off)
    private function drawDebugOverlay(dc as Graphics.Dc) as Void {}

    (:debug_on)
    private function drawDebugOverlay(dc as Graphics.Dc) as Void {
        dc.setAntiAlias(false);
        dc.setPenWidth(LayoutGenerated.PEN_WIDTH_DEBUG);

        var cx = LayoutGenerated.CX;
        var cy = LayoutGenerated.CY;
        var bg = FaceLogic.COLOR_BLACK;
        var smallFont = Graphics.FONT_SMALL;
        var smallFontH = dc.getFontHeight(smallFont);

        // 1. Grid & Screen Edge
        dc.setColor(FaceLogic.COLOR_RED, bg);
        dc.drawLine(cx, 0, cx, LayoutGenerated.HEIGHT);
        dc.drawLine(0, cy, LayoutGenerated.WIDTH, cy);
        dc.drawCircle(cx, cy, LayoutGenerated.SCREEN_R);

        // 2. Ring Guides (Center)
        dc.setColor(Graphics.COLOR_DK_GRAY, bg);
        dc.drawCircle(cx, cy, LayoutGenerated.RING_STEPS_R);

        // 3. Data Boundaries (Green)
        dc.setColor(FaceLogic.COLOR_GREEN, bg);

        // Huge Time Digits (using same cached metrics as renderDynamicUI)
        var hugeFontH = dc.getFontHeight(_timeFont);
        for (var i = 0; i < timeCharX.size(); i++) {
            dc.drawRectangle(timeCharX[i], LayoutGenerated.Y_TIME, timeWidths[i], hugeFontH);
        }

        // HR Group
        var hrTextW = dc.getTextWidthInPixels(data.hrStr, smallFont);
        var hrWidth = (LayoutGenerated.HR_TEXT_X + hrTextW) - LayoutGenerated.HR_LEFT;
        dc.drawRectangle(LayoutGenerated.HR_LEFT, LayoutGenerated.Y_HR, hrWidth, smallFontH);

        // Battery Group (battery glyph at BATT_BODY_X + left-justified text at BATT_TEXT_X)
        var battTextW = dc.getTextWidthInPixels(data.battStr, smallFont);
        var battWidth = (LayoutGenerated.BATT_TEXT_X + battTextW) - LayoutGenerated.BATT_BODY_X;
        dc.drawRectangle(LayoutGenerated.BATT_BODY_X, LayoutGenerated.Y_HR, battWidth, smallFontH);

        // Weather Group
        var l1W = dc.getTextWidthInPixels(data.weatherLine1, smallFont);
        if (data.weatherLine2.length() == 0) {
            dc.drawRectangle(cx - (l1W / 2), LayoutGenerated.Y_WEATHER, l1W, smallFontH);
        } else {
            dc.drawRectangle(cx - (l1W / 2), LayoutGenerated.Y_WEATHER_LINE1, l1W, smallFontH);
            var l2W = dc.getTextWidthInPixels(data.weatherLine2, smallFont);
            dc.drawRectangle(cx - (l2W / 2), LayoutGenerated.Y_WEATHER_LINE2, l2W, smallFontH);
        }

        // 4. Touch Targets (Cyan/Blue)
        dc.setColor(FaceLogic.COLOR_CYAN, bg);
        dc.drawRectangle(LayoutGenerated.TOUCH_HR_X1, LayoutGenerated.TOUCH_HR_Y1, LayoutGenerated.TOUCH_HR_W, LayoutGenerated.TOUCH_HR_H);
        dc.drawRectangle(LayoutGenerated.TOUCH_BATT_X1, LayoutGenerated.TOUCH_BATT_Y1, LayoutGenerated.TOUCH_BATT_W, LayoutGenerated.TOUCH_BATT_H);
        dc.drawRectangle(LayoutGenerated.TOUCH_TEMP_X1, LayoutGenerated.TOUCH_TEMP_Y1, LayoutGenerated.TOUCH_TEMP_W, LayoutGenerated.TOUCH_TEMP_H);
    }

    function onExitSleep() as Void {
        data.refreshOnWake();
        WatchUi.requestUpdate();
    }
}
