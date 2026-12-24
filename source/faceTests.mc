//
// faceTests.mc
// Unit test suite for FaceLogic, FaceRenderer, FaceComplications, FaceView, and LayoutGenerated
//

import Toybox.Test;
import Toybox.Lang;
import Toybox.Graphics;

//
// Mock DC for width and primitive call testing
//
(:test)
class MockDc extends $.Toybox.Lang.Object {
    var drawArcCalls as $.Toybox.Lang.Number = 0;
    var drawCircleCalls as $.Toybox.Lang.Number = 0;
    var setAntiAliasCalls as $.Toybox.Lang.Number = 0;
    var getTextWidthCalls as $.Toybox.Lang.Number = 0;
    var setClipCalls as $.Toybox.Lang.Number = 0;
    var clearClipCalls as $.Toybox.Lang.Number = 0;
    var lastDirection as $.Toybox.Graphics.ArcDirection = $.Toybox.Graphics.ARC_COUNTER_CLOCKWISE;
    var lastX as $.Toybox.Lang.Number = 0;
    var lastY as $.Toybox.Lang.Number = 0;
    var lastR as $.Toybox.Lang.Number = 0;
    var lastPenWidth as $.Toybox.Lang.Number = 0;
    var lastStart as $.Toybox.Lang.Number = 0;
    var lastEnd as $.Toybox.Lang.Float = 0.0;
    var fillRectangleCalls as $.Toybox.Lang.Number = 0;
    var fillCircleCalls as $.Toybox.Lang.Number = 0;
    var fillPolygonCalls as $.Toybox.Lang.Number = 0;
    var drawBitmapCalls as $.Toybox.Lang.Number = 0;
    var lastFgColor as $.Toybox.Graphics.ColorValue = $.Toybox.Graphics.COLOR_BLACK;
    var lastBgColor as $.Toybox.Graphics.ColorValue = $.Toybox.Graphics.COLOR_BLACK;
    var lastAntiAliasState as $.Toybox.Lang.Boolean = false;
    var antiAliasStates as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;
    var drawTextItems as $.Toybox.Lang.Array<$.Toybox.Lang.String> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;
    var drawTextX as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var drawTextBgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var drawTextAntiAlias as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;

    function getTextWidthInPixels(text as $.Toybox.Lang.String, font as $.Toybox.Graphics.FontType) as $.Toybox.Lang.Number {
        getTextWidthCalls++;
        return text.length() * 10;
    }

    function getFontHeight(font as $.Toybox.Graphics.FontType) as $.Toybox.Lang.Number {
        return 30;
    }

    function drawText(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, font as $.Toybox.Graphics.FontType, text as $.Toybox.Lang.String, justification as $.Toybox.Graphics.TextJustification) as Void {
        drawTextItems.add(text);
        drawTextX.add(x.toNumber());
        drawTextBgColors.add(lastBgColor);
        drawTextAntiAlias.add(lastAntiAliasState);
    }

    function drawBitmap(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, bitmap as $.Toybox.Graphics.BitmapType) as Void {
        drawBitmapCalls++;
    }

    function drawArc(x as $.Toybox.Lang.Number, y as $.Toybox.Lang.Number, r as $.Toybox.Lang.Number, d as $.Toybox.Graphics.ArcDirection, s as $.Toybox.Lang.Numeric, e as $.Toybox.Lang.Numeric) as Void {
        drawArcCalls++;
        lastX = x;
        lastY = y;
        lastR = r;
        lastDirection = d;
        lastStart = s.toNumber();
        lastEnd = e.toFloat();
    }

    function drawCircle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, r as $.Toybox.Lang.Numeric) as Void {
        drawCircleCalls++;
        lastX = x.toNumber();
        lastY = y.toNumber();
        lastR = r.toNumber();
    }

    function setAntiAlias(enable as $.Toybox.Lang.Boolean) as Void {
        setAntiAliasCalls++;
        lastAntiAliasState = enable;
        antiAliasStates.add(enable);
    }

    function setColor(f as $.Toybox.Graphics.ColorValue, b as $.Toybox.Graphics.ColorValue) as Void {
        lastFgColor = f;
        lastBgColor = b;
    }

    function setPenWidth(w as $.Toybox.Lang.Number) as Void {
        lastPenWidth = w;
    }
    function setClip(x as $.Toybox.Lang.Number, y as $.Toybox.Lang.Number, w as $.Toybox.Lang.Number, h as $.Toybox.Lang.Number) as Void {
        setClipCalls++;
    }
    function clearClip() as Void {
        clearClipCalls++;
    }
    function drawLine(x1 as $.Toybox.Lang.Numeric, y1 as $.Toybox.Lang.Numeric, x2 as $.Toybox.Lang.Numeric, y2 as $.Toybox.Lang.Numeric) as Void {}
    function drawRectangle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, w as $.Toybox.Lang.Numeric, h as $.Toybox.Lang.Numeric) as Void {}

    function fillCircle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, r as $.Toybox.Lang.Numeric) as Void {
        fillCircleCalls++;
    }

    function fillRectangle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, w as $.Toybox.Lang.Numeric, h as $.Toybox.Lang.Numeric) as Void {
        fillRectangleCalls++;
    }

    function fillPolygon(pts as $.Toybox.Lang.Array<$.Toybox.Lang.Array<$.Toybox.Lang.Number>>) as Void {
        fillPolygonCalls++;
    }
}

//
// Verify that generated layout geometry satisfies screen & ring invariants
//
(:test)
function testLayoutBoundaries(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assertEqual($.LayoutGenerated.CX, $.LayoutGenerated.WIDTH / 2);
    $.Toybox.Test.assertEqual($.LayoutGenerated.CY, $.LayoutGenerated.HEIGHT / 2);
    $.Toybox.Test.assert($.LayoutGenerated.RING_BATT_R + ($.LayoutGenerated.RING_WIDTH / 2) <= $.LayoutGenerated.SCREEN_R);
    $.Toybox.Test.assert($.LayoutGenerated.RING_STEPS_R + ($.LayoutGenerated.RING_WIDTH / 2) < $.LayoutGenerated.RING_BATT_R - ($.LayoutGenerated.RING_WIDTH / 2));
    $.Toybox.Test.assertEqual($.LayoutGenerated.ARC_START, 90);
    $.Toybox.Test.assertEqual($.LayoutGenerated.ARC_SPAN, 360);
    $.Toybox.Test.assert($.LayoutGenerated.Y_TIME > 0 && $.LayoutGenerated.Y_TIME + $.LayoutGenerated.HUGE_FONT_SIZE < $.LayoutGenerated.HEIGHT);
    return true;
}

//
// Verify touch target hitbox sanity, bounds, visual containment, and non-overlap
//
(:test)
function testTouchTargets(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_W > 20);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_H > 20);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_HR_X2 - $.LayoutGenerated.TOUCH_HR_X1, $.LayoutGenerated.TOUCH_HR_W);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_HR_Y2 - $.LayoutGenerated.TOUCH_HR_Y1, $.LayoutGenerated.TOUCH_HR_H);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_X1 >= 0 && $.LayoutGenerated.TOUCH_HR_X2 <= $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_Y1 >= 0 && $.LayoutGenerated.TOUCH_HR_Y2 <= $.LayoutGenerated.HEIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_X1 <= $.LayoutGenerated.HR_LEFT && $.LayoutGenerated.HR_TEXT_X <= $.LayoutGenerated.TOUCH_HR_X2);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_Y1 <= $.LayoutGenerated.Y_HR && $.LayoutGenerated.Y_HR <= $.LayoutGenerated.TOUCH_HR_Y2);

    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_W > 20);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_H > 20);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_TEMP_X2 - $.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_W);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_TEMP_Y2 - $.LayoutGenerated.TOUCH_TEMP_Y1, $.LayoutGenerated.TOUCH_TEMP_H);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_X1 >= 0 && $.LayoutGenerated.TOUCH_TEMP_X2 <= $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_Y1 >= 0 && $.LayoutGenerated.TOUCH_TEMP_Y2 <= $.LayoutGenerated.HEIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_X1 <= $.LayoutGenerated.CX && $.LayoutGenerated.CX <= $.LayoutGenerated.TOUCH_TEMP_X2);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_Y1 <= $.LayoutGenerated.Y_WEATHER && $.LayoutGenerated.Y_WEATHER <= $.LayoutGenerated.TOUCH_TEMP_Y2);

    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_Y2 < $.LayoutGenerated.TOUCH_TEMP_Y1);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_HR_Y1 + $.LayoutGenerated.TOUCH_TEMP_Y2, $.LayoutGenerated.HEIGHT);
    return true;
}

//
// Verify ratio calculation and clamping under various edge cases
//
(:test)
function testStepRatio(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(0, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, 10000), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(10000, 10000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(15000, 10000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(null, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(-100, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, 0), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, -1000), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, null), 0.5);

    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(0), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(80), 0.8);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(100), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(120), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(-5), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(null), 0.0);

    // Garmin COMPLICATION_TYPE_STEPS quirk: Float values >=10k are scaled in thousands (e.g. 10.0 -> 10000)
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(9999) == 9999);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(10.0) == 10000.0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(12.5) == 12500.0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(null) == null);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio($.FaceLogic.normalizeComplicationSteps(10.0), 5000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio($.FaceLogic.normalizeComplicationSteps(10.0), 20000), 0.5);

    // Quantized integer arc sweep degrees [0, ARC_SPAN]
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(-0.5), 0);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.0), 0);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.0027), 0);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.0028), 1);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.25), 90);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.5), 180);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.75), 270);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(0.9999), 359);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(1.0), 360);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(1.5), 360);
    var nanRatio = $.Toybox.Math.sqrt(-1.0).toFloat();
    $.Toybox.Test.assert(nanRatio != nanRatio);
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(nanRatio), 0);
    return true;
}

//
// Regression Test: Verify that COLOR_TRANSPARENT is active on EVERY drawText call in renderDynamicUI
//
(:test)
function testTransparencyRegression(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();
    var view = new $.FaceView();

    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.drawTextBgColors.size(), 6);
    for (var i = 0; i < mockDc.drawTextBgColors.size(); i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }
    return true;
}

//
// Regression Test: Verify AA is enabled during the 4 vector time digits and disabled for bitmap HR/Temp
//
(:test)
function testMainDcSmoothness(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();
    var view = new $.FaceView();

    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.setAntiAliasCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[0], true);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[1], false);

    $.Toybox.Test.assertEqual(mockDc.drawTextAntiAlias.size(), 6);
    for (var i = 0; i < 4; i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextAntiAlias[i], true);
    }
    $.Toybox.Test.assertEqual(mockDc.drawTextAntiAlias[4], false);
    $.Toybox.Test.assertEqual(mockDc.drawTextAntiAlias[5], false);
    return true;
}

//
// Verify off-screen static buffer allocation, recovery when null, and no-op when already valid
//
(:test)
function testStaticBufferRecovery(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    view.staticBuffer = null;
    view.data.needsBackgroundRedraw = false;
    view.initializeStaticBuffer();
    var bufRef = view.staticBuffer as $.Toybox.Graphics.BufferedBitmapReference?;
    $.Toybox.Test.assert(bufRef != null && bufRef.get() != null);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, true);

    // Calling initializeStaticBuffer again when buffer is valid should be a no-op
    view.data.needsBackgroundRedraw = false;
    view.initializeStaticBuffer();
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    return true;
}

//
// Verify heart rate and temperature string formatting
//
(:test)
function testStringFormatting(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    // 1. Heart Rate
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(75), "75");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(0), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(-1), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(255), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(null), "--");

    // 2. Temperature (Celsius, rounded)
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22), "22°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22.4), "22°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22.8), "23°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-0.4), "0°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5), "-5°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5.4), "-5°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5.6), "-6°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(0), "0°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(null), "--°");
    return true;
}

//
// Verify width and character caching across renderDynamicUI calls
//
(:test)
function testWidthCacheInvalidation(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    var mockDc = new MockDc();

    $.Toybox.Test.assertEqual(view.lastHour, -1);
    $.Toybox.Test.assertEqual(view.lastMin, -1);

    // 1. First render at 10:41 measures unique digits "1", "0", "4" (second "1" hits cache)
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(view.lastHour, 10);
    $.Toybox.Test.assertEqual(view.lastMin, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 3);

    // 2. Second render at same minute reuses cached metrics
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 3);

    // 3. Minute change to 10:42 measures only new digit "2" and updates strings and coordinates
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 42);
    $.Toybox.Test.assertEqual(view.lastHour, 10);
    $.Toybox.Test.assertEqual(view.lastMin, 42);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 4);
    $.Toybox.Test.assertEqual(view.timeCharStrings.size(), 4);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "1");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "4");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "2");

    var expectedTotalW = (10 * 4) + (3 * $.LayoutGenerated.TIME_TRACKING);
    $.Toybox.Test.assertEqual(view.timeCharX[0], $.LayoutGenerated.CX - (expectedTotalW / 2));
    for (var i = 0; i < 4; i++) {
        $.Toybox.Test.assertEqual(view.timeWidths[i], 10);
        if (i > 0) {
            $.Toybox.Test.assertEqual(view.timeCharX[i] - view.timeCharX[i - 1], view.timeWidths[i - 1] + $.LayoutGenerated.TIME_TRACKING);
        }
    }

    // 4. Leading-zero minute/hour change to 04:02 reuses already cached digits with zero new width calls
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 4, 2);
    $.Toybox.Test.assertEqual(view.lastHour, 4);
    $.Toybox.Test.assertEqual(view.lastMin, 2);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 4);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "4");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "2");

    // 5. onLayout loads vector font and invalidates lastHour/lastMin and _digitWidths cache
    view.onLayout(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.lastHour, -1);
    $.Toybox.Test.assertEqual(view.lastMin, -1);
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 7);
    return true;
}

//
// Verify Heart Polygon geometric sanity and horizontal symmetry
//
(:test)
function testPolygonSanity(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var pts = $.LayoutGenerated.HEART_POLY;
    $.Toybox.Test.assertEqual(pts.size(), 3);
    $.Toybox.Test.assertEqual(pts[0][1], pts[1][1]);
    $.Toybox.Test.assert(pts[2][1] > pts[0][1]);
    $.Toybox.Test.assert(pts[0][0] < pts[2][0] && pts[2][0] < pts[1][0]);
    $.Toybox.Test.assertEqual(pts[0][0] + pts[1][0], 2 * pts[2][0]);
    return true;
}

//
// Verify battery color transitions based on ratio thresholds
//
(:test)
function testBatteryColorLogic(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.21), $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.20), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.05), $.FaceLogic.COLOR_RED);
    return true;
}

//
// Verify complication state updates, null/sentinel handling, type safety, and redraw flags
//
(:test)
function testComplicationUpdates(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var comps = new $.FaceComplications();
    comps.needsBackgroundRedraw = false;
    comps.batteryRatio = 0.0;
    comps.stepRatio = 0.0;
    comps.hrStr = $.FaceLogic.STR_DASHES;
    comps.tempStr = $.FaceLogic.STR_TEMP_DASHES;

    // 1. Battery update sets ratio and triggers background redraw
    var battId = comps.idBattery;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, 80.0), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.8);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    // Duplicate battery update returns false and does not re-trigger background redraw
    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, 80.0), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // Sub-degree battery change (80.0 and 80.1 both quantize to 288 deg, green) skips redraw
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, 80.1), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // Battery color threshold crossing within the same degree (20.0 red -> 20.1 green, both 72 deg) still redraws
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, 20.0), true);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);
    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, 20.1), true);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(comps.batteryRatio), $.FaceLogic.COLOR_GREEN);

    // Null and non-numeric battery clear ratio to 0.0
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, null), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);
    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, 50.0), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(battId, "bad"), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.0);

    // 2. Steps update sets ratio and triggers background redraw
    comps.needsBackgroundRedraw = false;
    var stepsId = comps.idSteps;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5000), true);
    $.Toybox.Test.assert(comps.stepRatio > 0.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5000), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, null), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    // Float steps >= 10,000 (Garmin returns thousands as Float, e.g. 10.0 for 10,000 steps)
    comps.needsBackgroundRedraw = false;
    var actInfo = $.Toybox.ActivityMonitor.getInfo();
    var activeGoal = (actInfo != null) ? actInfo.stepGoal : null;
    var expectedFloatRatio = $.FaceLogic.getStepRatio(10000.0, activeGoal);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 10.0), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, expectedFloatRatio);
    $.Toybox.Test.assert(comps.stepRatio > 0.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, "bad"), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.0);

    // Sub-degree steps change skips redraw; crossing into next degree triggers redraw
    var effectiveGoal = (activeGoal != null && activeGoal > 0) ? activeGoal.toFloat() : $.FaceLogic.DEFAULT_STEP_GOAL;
    var baseSteps = (effectiveGoal * 0.501).toNumber();
    var nextDegSteps = (effectiveGoal * 0.51).toNumber();
    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, baseSteps), true);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);
    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, baseSteps + 1), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, nextDegSteps), true);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);
    comps.needsBackgroundRedraw = false;

    // 3. Heart rate update formats string and does NOT trigger static background redraw
    var hrId = comps.idHR;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 68), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "68");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // Duplicate HR update returns false
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 68), false);

    // Non-positive sentinels (-1, 0) reset HR display to dashes
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, -1), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 70), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 0), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");

    // Null and non-numeric values safely reset stale HR display to dashes without redrawing static buffer
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, null), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, "invalid"), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 4. Weather temperature update formats rounded string and does NOT trigger static background redraw
    var tempId = comps.idWeatherTemp;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 19.6), true);
    $.Toybox.Test.assertEqual(comps.tempStr, "20°");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // Fractional change rounding to same integer returns false
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 20.1), false);

    // Null and non-numeric temperature clear stale display to "--°" without redrawing static buffer
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, null), true);
    $.Toybox.Test.assertEqual(comps.tempStr, "--°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 18.0), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, "bad"), true);
    $.Toybox.Test.assertEqual(comps.tempStr, "--°");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 5. Unrecognized complication ID is ignored cleanly
    var unknownId = new $.Toybox.Complications.Id($.Toybox.Complications.COMPLICATION_TYPE_CALORIES);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(unknownId, 1234), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);
    return true;
}

//
// Verify that all colors rendered into the 2-bit paletted static buffer exist in getRequiredPalette()
//
(:test)
function testPaletteCompleteness(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var palette = $.FaceLogic.getRequiredPalette();
    $.Toybox.Test.assert(palette.size() <= 4);

    var staticColors = [
        $.FaceLogic.COLOR_BLACK,             // Background clear
        $.FaceLogic.getBatteryColor(0.80),   // Normal battery ring
        $.FaceLogic.getBatteryColor(0.10),   // Low battery ring
        $.FaceLogic.COLOR_CYAN,              // Steps ring
        $.FaceLogic.COLOR_RED                // Heart icon
    ];

    for (var i = 0; i < staticColors.size(); i++) {
        $.Toybox.Test.assert(palette.indexOf(staticColors[i]) != -1);
    }
    return true;
}

//
// Verify FaceRenderer primitives directly
//
(:test)
function testFaceRenderer(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();

    // 1. Test Ring Arc (50% clockwise from 12 o'clock lands at 270 deg)
    $.FaceRenderer.drawRingArc(
        mockDc as $.Toybox.Graphics.Dc,
        $.LayoutGenerated.RING_BATT_R,
        0.5,
        $.FaceLogic.COLOR_RED
    );
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastX, $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(mockDc.lastY, $.LayoutGenerated.CY);
    $.Toybox.Test.assertEqual(mockDc.lastR, $.LayoutGenerated.RING_BATT_R);
    $.Toybox.Test.assertEqual(mockDc.lastPenWidth, $.LayoutGenerated.RING_WIDTH);
    $.Toybox.Test.assertEqual(mockDc.lastFgColor, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.lastBgColor, $.FaceLogic.COLOR_BLACK);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, $.LayoutGenerated.ARC_START);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 270.0);

    // 2. Test Heart Icon (2 lobes + 1 triangle polygon)
    $.FaceRenderer.drawHeartIcon(mockDc as $.Toybox.Graphics.Dc, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonCalls, 1);

    // 3. Test Tight Text (characters and X positions)
    var charX = [100, 110, 120] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var chars = ["1", "2", "3"] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;
    $.FaceRenderer.drawCachedTightText(mockDc as $.Toybox.Graphics.Dc, :mockFont as $.Toybox.Graphics.FontDefinition, chars, charX);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems.size(), 3);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems[0], "1");
    $.Toybox.Test.assertEqual(mockDc.drawTextItems[1], "2");
    $.Toybox.Test.assertEqual(mockDc.drawTextItems[2], "3");
    $.Toybox.Test.assertEqual(mockDc.drawTextX[0], 100);
    $.Toybox.Test.assertEqual(mockDc.drawTextX[1], 110);
    $.Toybox.Test.assertEqual(mockDc.drawTextX[2], 120);
    return true;
}

//
// Verify full static render pass (background clear, unclipped rings, heart icon, and no setAntiAlias on static buffer)
//
(:test)
function testAlwaysOnStaticUI(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    var mockDc = new MockDc();

    view.data.batteryRatio = 0.5;
    view.data.stepRatio = 0.5;
    view.renderStatic(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(mockDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.setAntiAliasCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.setClipCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.clearClipCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonCalls, 1);

    // Full 100% rings use drawCircle with no clipping
    var fullDc = new MockDc();
    view.data.batteryRatio = 1.0;
    view.data.stepRatio = 1.0;
    view.renderStatic(fullDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(fullDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(fullDc.setAntiAliasCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.setClipCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.clearClipCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.drawCircleCalls, 2);
    $.Toybox.Test.assertEqual(fullDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(fullDc.fillPolygonCalls, 1);
    return true;
}

//
// Verify that ring arc clamping prevents out-of-bounds spans and start == end 360-deg artifacts
//
(:test)
function testRingArcClamping(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();

    // Ratio > 1.0 draws full circle via drawCircle without drawArc
    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 1.5, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);

    // Ratio == 1.0 also draws full circle via drawCircle without drawArc
    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 1.0, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastX, $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(mockDc.lastY, $.LayoutGenerated.CY);
    $.Toybox.Test.assertEqual(mockDc.lastR, 100);
    $.Toybox.Test.assertEqual(mockDc.lastPenWidth, $.LayoutGenerated.RING_WIDTH);
    $.Toybox.Test.assertEqual(mockDc.lastFgColor, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.lastBgColor, $.FaceLogic.COLOR_BLACK);

    // Ratio 0.9999 sweeps 359 deg clockwise from 90 to 91 deg (no premature full-circle snap)
    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    mockDc.lastEnd = 0.0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.9999, $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, 90);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 91.0);

    // Ratio 0.99 sweeps 356 deg clockwise from 90 to 94 deg
    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    mockDc.lastEnd = 0.0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.99, $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, 90);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 94.0);

    // Quarter-turn ratios clockwise from 12 o'clock (90 deg)
    mockDc.drawArcCalls = 0;
    mockDc.lastEnd = 0.0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.75, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, 90);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 180.0);

    mockDc.drawArcCalls = 0;
    mockDc.lastEnd = -1.0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.25, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, 90);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 0.0);

    // Exact 1-degree truncation boundary: 0.0027 * 360 = 0.972 -> 0 (skip), 0.0028 * 360 = 1.008 -> 1 deg
    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.0027, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);

    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    mockDc.lastEnd = 0.0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.0028, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 89.0);
    $.Toybox.Test.assert(mockDc.lastEnd != mockDc.lastStart);

    // Ratio <= 0 does not draw
    mockDc.drawArcCalls = 0;
    mockDc.drawCircleCalls = 0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.0, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);

    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, -0.5, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    return true;
}

//
// Verify FaceDelegate touch hitbox routing for HR, Temperature, edges, and miss coordinates
//
(:test)
function testDelegateHitboxes(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    var delegate = new $.FaceDelegate(view);

    // Inside HR hitbox (center + inclusive corners)
    var hrCenterX = ($.LayoutGenerated.TOUCH_HR_X1 + $.LayoutGenerated.TOUCH_HR_X2) / 2;
    var hrCenterY = ($.LayoutGenerated.TOUCH_HR_Y1 + $.LayoutGenerated.TOUCH_HR_Y2) / 2;
    var hrHit = delegate.getComplicationAt(hrCenterX, hrCenterY);
    $.Toybox.Test.assert(hrHit != null && hrHit.equals(view.data.idHR));
    var hrTopLeft = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X1, $.LayoutGenerated.TOUCH_HR_Y1);
    $.Toybox.Test.assert(hrTopLeft != null && hrTopLeft.equals(view.data.idHR));
    var hrBottomRight = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X2, $.LayoutGenerated.TOUCH_HR_Y2);
    $.Toybox.Test.assert(hrBottomRight != null && hrBottomRight.equals(view.data.idHR));

    // Just outside HR hitbox (1px outside all 4 edges)
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X1 - 1, hrCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X2 + 1, hrCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(hrCenterX, $.LayoutGenerated.TOUCH_HR_Y1 - 1) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(hrCenterX, $.LayoutGenerated.TOUCH_HR_Y2 + 1) == null);

    // Inside Temperature hitbox (center + inclusive corners)
    var tempCenterX = ($.LayoutGenerated.TOUCH_TEMP_X1 + $.LayoutGenerated.TOUCH_TEMP_X2) / 2;
    var tempCenterY = ($.LayoutGenerated.TOUCH_TEMP_Y1 + $.LayoutGenerated.TOUCH_TEMP_Y2) / 2;
    var tempHit = delegate.getComplicationAt(tempCenterX, tempCenterY);
    $.Toybox.Test.assert(tempHit != null && tempHit.equals(view.data.idWeatherTemp));
    var tempTopLeft = delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_Y1);
    $.Toybox.Test.assert(tempTopLeft != null && tempTopLeft.equals(view.data.idWeatherTemp));
    var tempBottomRight = delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X2, $.LayoutGenerated.TOUCH_TEMP_Y2);
    $.Toybox.Test.assert(tempBottomRight != null && tempBottomRight.equals(view.data.idWeatherTemp));

    // Just outside Temperature hitbox (1px outside edges)
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X1 - 1, tempCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X2 + 1, tempCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(tempCenterX, $.LayoutGenerated.TOUCH_TEMP_Y1 - 1) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(tempCenterX, $.LayoutGenerated.TOUCH_TEMP_Y2 + 1) == null);

    // Outside both hitboxes (center of clock & bottom bezel)
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.CX, $.LayoutGenerated.CY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.CX, $.LayoutGenerated.HEIGHT - 5) == null);
    return true;
}

//
// Verify end-to-end FaceView lifecycle (onLayout, real 2-bit paletted BufferedBitmap render in onUpdate, and FaceApp.onStop)
//
(:test)
function testViewLifecycle(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var app = new $.FaceApp();
    var view = new $.FaceView();
    var mockDc = new MockDc();

    // 1. onLayout loads vector font and allocates the 2-bit static buffer
    view.onLayout(mockDc as $.Toybox.Graphics.Dc);
    var buf = view.initializeStaticBuffer();
    $.Toybox.Test.assert(buf != null);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, true);

    // 2. First onUpdate renders into the real paletted BufferedBitmap DC, clears flag, and blits
    view.data.batteryRatio = 0.75;
    view.data.stepRatio = 0.50;
    view.onUpdate(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems.size(), 6);

    // 3. Second onUpdate reuses cached buffer and blits again
    view.onUpdate(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapCalls, 2);

    // 4. Full 100% rings exercise dc.drawCircle with RING_WIDTH on the real 2-bit paletted BufferedBitmap DC
    view.data.batteryRatio = 1.0;
    view.data.stepRatio = 1.0;
    view.data.needsBackgroundRedraw = true;
    view.onUpdate(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapCalls, 3);

    // 5. App shutdown unregisters complication callback and unsubscribes cleanly
    app.onStop(null);
    return true;
}
