//
// FaceView.mc
// Specialized Watch Face View for Fenix 8 Solar 47mm (MIP)
//

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

class FaceView extends $.Toybox.WatchUi.WatchFace {

    public var hour as $.Toybox.Lang.Number = 0;
    public var min as $.Toybox.Lang.Number = 0;

    public var lastTimeStr as $.Toybox.Lang.String = "";
    public var timeWidths as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [0, 0, 0, 0] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    public var timeCharX as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [0, 0, 0, 0] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    public var timeCharStrings as $.Toybox.Lang.Array<$.Toybox.Lang.String> = ["", "", "", ""] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;

    // Data Controller
    public var data as FaceComplications;

    // Static Background Buffer (Track arcs and heart icon)
    public var staticBuffer as $.Toybox.Graphics.BufferedBitmapReference? = null;
    private var _hugeFont as $.Toybox.Graphics.VectorFont? = null;
    private var _hugeFontHeight as $.Toybox.Lang.Number = 0;

    function initialize() {
        WatchFace.initialize();
        data = new FaceComplications();
    }

    //
    // Set up UI component dimensions and initial data
    //
    function onLayout(dc as $.Toybox.Graphics.Dc) as Void {
        _hugeFont = $.Toybox.Graphics.getVectorFont({
            :face => "RobotoCondensedBold",
            :size => $.LayoutGenerated.HUGE_FONT_SIZE
        });

        var font = _hugeFont != null ? _hugeFont : $.Toybox.Graphics.FONT_NUMBER_THAI_HOT;
        _hugeFontHeight = dc.getFontHeight(font);

        initializeStaticBuffer();
    }

    //
    // Initialize the off-screen buffer for static elements
    //
    public function initializeStaticBuffer() as Void {
        if (staticBuffer != null && staticBuffer.get() != null) { return; }
        staticBuffer = $.Toybox.Graphics.createBufferedBitmap({
            :width => $.LayoutGenerated.WIDTH,
            :height => $.LayoutGenerated.HEIGHT,
            :palette => FaceLogic.getRequiredPalette()
        });
        data.needsBackgroundRedraw = true;
    }

    //
    // Main Rendering Loop
    //
    function onUpdate(dc as $.Toybox.Graphics.Dc) as Void {
        if (staticBuffer == null || staticBuffer.get() == null) {
            initializeStaticBuffer();
        }
        dc.setAntiAlias(false);
        dc.clearClip();

        var clockTime = $.Toybox.System.getClockTime();
        hour = clockTime.hour;
        min = clockTime.min;

        if (data.needsBackgroundRedraw) {
            updateStaticBuffer();
            data.needsBackgroundRedraw = false;
        }

        var bufferRef = staticBuffer;
        var buffer = (bufferRef != null) ? bufferRef.get() : null;
        if (buffer instanceof $.Toybox.Graphics.BufferedBitmap) {
            dc.drawBitmap(0, 0, buffer);
        } else {
            renderStatic(dc);
        }

        renderDynamicUI(dc);
        drawDebugOverlay(dc);
    }

    private function updateStaticBuffer() as Void {
        var bufferRef = staticBuffer;
        if (bufferRef == null) { return; }
        var buffer = bufferRef.get();
        if (!(buffer instanceof $.Toybox.Graphics.BufferedBitmap)) { return; }
        renderStatic(buffer.getDc());
    }

    public function renderStatic(dc as $.Toybox.Graphics.Dc) as Void {
        // Use fillRectangle for a more robust clear on MIP drivers
        dc.setColor($.FaceLogic.COLOR_BLACK, $.FaceLogic.COLOR_BLACK);
        dc.fillRectangle(0, 0, $.LayoutGenerated.WIDTH, $.LayoutGenerated.HEIGHT);

        renderAllRings(dc);
        $.FaceRenderer.drawHeartIcon(dc, $.FaceLogic.COLOR_RED);
    }

    private function renderAllRings(dc as $.Toybox.Graphics.Dc) as Void {
        // Apply horizontal clip to straighten the top edges of the rings
        dc.setClip(0, $.LayoutGenerated.RING_CLIP_Y, $.LayoutGenerated.WIDTH, $.LayoutGenerated.RING_CLIP_H);

        // 1. Battery Ring (Outer)
        $.FaceRenderer.drawRingArc(dc, $.LayoutGenerated.RING_BATT_R, data.batteryRatio, $.FaceLogic.getBatteryColor(data.batteryRatio));

        // 2. Steps Ring (Inner)
        $.FaceRenderer.drawRingArc(dc, $.LayoutGenerated.RING_STEPS_R, data.stepRatio, $.FaceLogic.COLOR_CYAN);

        dc.clearClip();
    }

    private function updateTimeMetrics(dc as $.Toybox.Graphics.Dc, timeStr as $.Toybox.Lang.String, font as $.Toybox.Graphics.FontDefinition or $.Toybox.Graphics.VectorFont) as Void {
        lastTimeStr = timeStr;
        var chars = timeStr.toCharArray();
        var totalW = 0;
        for (var i = 0; i < 4; i++) {
            var charStr = chars[i].toString();
            timeCharStrings[i] = charStr;
            var w = dc.getTextWidthInPixels(charStr, font) as $.Toybox.Lang.Number;
            timeWidths[i] = w;
            totalW += w;
            if (i < 3) { totalW += $.LayoutGenerated.TIME_TRACKING; }
        }
        var curX = ($.LayoutGenerated.CX - (totalW / 2)) as $.Toybox.Lang.Number;
        for (var i = 0; i < 4; i++) {
            timeCharX[i] = curX;
            curX += timeWidths[i] + $.LayoutGenerated.TIME_TRACKING;
        }
    }

    public function renderDynamicUI(dc as $.Toybox.Graphics.Dc) as Void {
        dc.setAntiAlias(true);

        var font = _hugeFont != null ? _hugeFont : $.Toybox.Graphics.FONT_NUMBER_THAI_HOT;
        var timeStr = $.FaceLogic.getTimeString(hour, min);

        // Ensure metrics are up to date if time changed
        if (!timeStr.equals(lastTimeStr)) {
            updateTimeMetrics(dc, timeStr, font);
        }

        $.FaceRenderer.drawCachedTightText(dc, font, timeCharStrings, timeCharX, timeWidths, _hugeFontHeight);

        dc.setColor($.FaceLogic.COLOR_WHITE, $.Toybox.Graphics.COLOR_TRANSPARENT);
        dc.drawText($.LayoutGenerated.HR_TEXT_X, $.LayoutGenerated.Y_HR, $.Toybox.Graphics.FONT_SMALL, data.hrStr, $.Toybox.Graphics.TEXT_JUSTIFY_LEFT);

        // Temperature Centered
        dc.drawText($.LayoutGenerated.CX, $.LayoutGenerated.Y_WEATHER, $.Toybox.Graphics.FONT_SMALL, data.tempStr, $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);

        dc.setAntiAlias(false);
    }

    (:debug_off)
    private function drawDebugOverlay(dc as $.Toybox.Graphics.Dc) as Void {}

    (:debug_on)
    private function drawDebugOverlay(dc as $.Toybox.Graphics.Dc) as Void {
        dc.setAntiAlias(false);
        dc.setPenWidth($.LayoutGenerated.PEN_WIDTH_DEBUG);

        var cx = $.LayoutGenerated.CX;
        var cy = $.LayoutGenerated.CY;
        var bg = $.FaceLogic.COLOR_BLACK;
        var smallFont = $.Toybox.Graphics.FONT_SMALL;
        var smallFontH = dc.getFontHeight(smallFont);

        // 1. Grid & Screen Edge
        dc.setColor($.FaceLogic.COLOR_RED, bg);
        dc.drawLine(cx, 0, cx, $.LayoutGenerated.HEIGHT);
        dc.drawLine(0, cy, $.LayoutGenerated.WIDTH, cy);
        dc.drawCircle(cx, cy, $.LayoutGenerated.SCREEN_R);

        // 2. Ring Guides (Centers)
        dc.setColor($.FaceLogic.COLOR_DK_GRAY, bg);
        dc.drawCircle(cx, cy, $.LayoutGenerated.RING_BATT_R);
        dc.drawCircle(cx, cy, $.LayoutGenerated.RING_STEPS_R);

        // 3. Data Boundaries (Green)
        dc.setColor($.FaceLogic.COLOR_GREEN, bg);

        // HR Group
        var hrTextW = dc.getTextWidthInPixels(data.hrStr, smallFont);
        var hrWidth = ($.LayoutGenerated.HR_TEXT_X + hrTextW) - $.LayoutGenerated.HR_LEFT;
        dc.drawRectangle($.LayoutGenerated.HR_LEFT, $.LayoutGenerated.Y_HR, hrWidth, smallFontH);

        // Temperature Group
        var tempTextW = dc.getTextWidthInPixels(data.tempStr, smallFont);
        var tempStartX = cx - (tempTextW / 2);
        dc.drawRectangle(tempStartX, $.LayoutGenerated.Y_WEATHER, tempTextW, smallFontH);

        // 4. Touch Targets (Cyan/Blue)
        dc.setColor($.FaceLogic.COLOR_CYAN, bg);

        // HR Touch Target
        dc.drawRectangle($.LayoutGenerated.TOUCH_HR_X1, $.LayoutGenerated.TOUCH_HR_Y1, $.LayoutGenerated.TOUCH_HR_W, $.LayoutGenerated.TOUCH_HR_H);

        // Temp Touch Target
        dc.drawRectangle($.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_Y1, $.LayoutGenerated.TOUCH_TEMP_W, $.LayoutGenerated.TOUCH_TEMP_H);
    }

    function onExitSleep() as Void {
        data.refreshFromComplications(); // Query latest values immediately on wake
        $.Toybox.WatchUi.requestUpdate();
    }
}
