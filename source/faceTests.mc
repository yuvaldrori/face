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
    var setAntiAliasCalls as $.Toybox.Lang.Number = 0;
    var getTextWidthCalls as $.Toybox.Lang.Number = 0;
    var lastStart as $.Toybox.Lang.Number = 0;
    var lastEnd as $.Toybox.Lang.Float = 0.0;
    var fillRectangleCalls as $.Toybox.Lang.Number = 0;
    var fillCircleCalls as $.Toybox.Lang.Number = 0;
    var fillPolygonCalls as $.Toybox.Lang.Number = 0;
    var lastBgColor as $.Toybox.Graphics.ColorValue = $.Toybox.Graphics.COLOR_BLACK;
    var lastAntiAliasState as $.Toybox.Lang.Boolean = false;
    var antiAliasStates as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;
    var drawTextItems as $.Toybox.Lang.Array<$.Toybox.Lang.String> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;

    function getTextWidthInPixels(text as $.Toybox.Lang.String, font as $.Toybox.Graphics.FontDefinition) as $.Toybox.Lang.Number {
        getTextWidthCalls++;
        return text.length() * 10;
    }

    function getFontHeight(font as $.Toybox.Graphics.FontDefinition) as $.Toybox.Lang.Number {
        return 30;
    }

    function drawText(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, font as $.Toybox.Graphics.FontDefinition, text as $.Toybox.Lang.String, justification as $.Toybox.Graphics.TextJustification) as Void {
        drawTextItems.add(text);
    }

    function drawArc(x as $.Toybox.Lang.Number, y as $.Toybox.Lang.Number, r as $.Toybox.Lang.Number, d as $.Toybox.Graphics.ArcDirection, s as $.Toybox.Lang.Numeric, e as $.Toybox.Lang.Numeric) as Void {
        drawArcCalls++;
        lastStart = s.toNumber();
        lastEnd = e.toFloat();
    }

    function setAntiAlias(enable as $.Toybox.Lang.Boolean) as Void {
        setAntiAliasCalls++;
        lastAntiAliasState = enable;
        antiAliasStates.add(enable);
    }

    function setColor(f as $.Toybox.Graphics.ColorValue, b as $.Toybox.Graphics.ColorValue) as Void {
        lastBgColor = b;
    }

    function setPenWidth(w as $.Toybox.Lang.Number) as Void {}
    function setClip(x as $.Toybox.Lang.Number, y as $.Toybox.Lang.Number, w as $.Toybox.Lang.Number, h as $.Toybox.Lang.Number) as Void {}
    function clearClip() as Void {}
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
// Verify that generated layout geometry fits within the 260x260 screen
//
(:test)
function testLayoutBoundaries(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assertEqual($.LayoutGenerated.CX, 130);
    $.Toybox.Test.assertEqual($.LayoutGenerated.CY, 130);
    $.Toybox.Test.assertEqual($.LayoutGenerated.RING_WIDTH, 12);
    $.Toybox.Test.assertEqual($.LayoutGenerated.RING_BATT_R, 120);
    $.Toybox.Test.assertEqual($.LayoutGenerated.RING_STEPS_R, 106);
    $.Toybox.Test.assertEqual($.LayoutGenerated.RING_CLIP_Y + $.LayoutGenerated.RING_CLIP_H, $.LayoutGenerated.HEIGHT);
    return true;
}

//
// Verify touch target hitbox sanity and consistency with LayoutGenerated
//
(:test)
function testTouchTargets(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_W > 20);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_H > 20);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_HR_X2 - $.LayoutGenerated.TOUCH_HR_X1, $.LayoutGenerated.TOUCH_HR_W);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_HR_Y2 - $.LayoutGenerated.TOUCH_HR_Y1, $.LayoutGenerated.TOUCH_HR_H);

    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_W > 20);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_H > 20);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_TEMP_X2 - $.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_W);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_TEMP_Y2 - $.LayoutGenerated.TOUCH_TEMP_Y1, $.LayoutGenerated.TOUCH_TEMP_H);
    return true;
}

//
// Verify ratio calculation and clamping under various edge cases
//
(:test)
function testStepRatio(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, 10000), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(10000, 10000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(15000, 10000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(null, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(-100, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, 0), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, null), 0.5);
    return true;
}

//
// Regression Test: Verify that COLOR_TRANSPARENT is used for text to prevent "biting"
//
(:test)
function testTransparencyRegression(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();
    var widths = [10, 10, 10] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var charX = [100, 110, 120] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var chars = ["1", "2", "3"] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;

    $.FaceRenderer.drawCachedTightText(mockDc as $.Toybox.Graphics.Dc, :mockFont as $.Toybox.Graphics.FontDefinition, chars, charX, widths, 30);
    $.Toybox.Test.assertEqual(mockDc.lastBgColor, $.Toybox.Graphics.COLOR_TRANSPARENT);
    return true;
}

//
// Regression Test: Verify that setAntiAlias() is NEVER called on the static buffer path
//
(:test)
function testAntiAliasShieldValidation(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();
    var view = new $.FaceView();

    view.renderStatic(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(mockDc.setAntiAliasCalls, 0);
    return true;
}

//
// Regression Test: Verify that anti-aliasing is enabled for text on the main DC and disabled afterwards
//
(:test)
function testMainDcSmoothness(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();
    var view = new $.FaceView();

    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(mockDc.setAntiAliasCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[0], true);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[1], false);
    return true;
}

//
// Verify off-screen static buffer allocation and recovery when null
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
    return true;
}

//
// Verify time, heart rate, and temperature string formatting
//
(:test)
function testStringFormatting(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    // 1. Time (zero-padded 4-digit string)
    $.Toybox.Test.assertEqual($.FaceLogic.getTimeString(13, 15), "1315");
    $.Toybox.Test.assertEqual($.FaceLogic.getTimeString(9, 5), "0905");
    $.Toybox.Test.assertEqual($.FaceLogic.getTimeString(0, 0), "0000");

    // 2. Heart Rate
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(75), "75");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(null), "--");

    // 3. Temperature
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22), "22°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22.8), "22°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5), "-5°");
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

    $.Toybox.Test.assertEqual(view.lastTimeStr, "");

    // 1. First render at 10:41 populates the 4-character cache
    view.hour = 10;
    view.min = 41;
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.lastTimeStr, "1041");
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 4);

    // 2. Second render at same minute reuses cached widths
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 4);

    // 3. Minute change to 10:42 invalidates cache and updates character strings
    view.min = 42;
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.lastTimeStr, "1042");
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 8);
    $.Toybox.Test.assertEqual(view.timeCharStrings.size(), 4);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "1");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "4");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "2");
    return true;
}

//
// Verify Heart Polygon geometric sanity
//
(:test)
function testPolygonSanity(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var pts = $.LayoutGenerated.HEART_POLY;
    $.Toybox.Test.assertEqual(pts.size(), 3);
    $.Toybox.Test.assert(pts[2][1] > pts[0][1]);
    $.Toybox.Test.assert(pts[2][1] > pts[1][1]);
    $.Toybox.Test.assert(pts[0][0] != pts[1][0]);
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
// Verify complication state updates, sentinel handling, and redraw flags
//
(:test)
function testComplicationUpdates(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var comps = new $.FaceComplications();
    comps.needsBackgroundRedraw = false;

    // 1. Battery update sets ratio and triggers background redraw
    $.Toybox.Test.assert(comps.idBattery != null);
    comps.updateComplicationValue(comps.idBattery as $.Toybox.Complications.Id, 80.0);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.8);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    // Duplicate battery update does not re-trigger background redraw
    comps.needsBackgroundRedraw = false;
    comps.updateComplicationValue(comps.idBattery as $.Toybox.Complications.Id, 80.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 2. Heart rate update formats string and does NOT trigger static background redraw
    $.Toybox.Test.assert(comps.idHR != null);
    comps.updateComplicationValue(comps.idHR as $.Toybox.Complications.Id, 68);
    $.Toybox.Test.assertEqual(comps.hrStr, "68");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // Sentinel -1 resets HR display to dashes
    comps.updateComplicationValue(comps.idHR as $.Toybox.Complications.Id, -1);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");

    // 3. Weather temperature update formats string and does NOT trigger static background redraw
    $.Toybox.Test.assert(comps.idWeatherTemp != null);
    comps.updateComplicationValue(comps.idWeatherTemp as $.Toybox.Complications.Id, 19.6);
    $.Toybox.Test.assertEqual(comps.tempStr, "19°");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);
    return true;
}

//
// Verify that all colors rendered into the paletted static buffer exist in getRequiredPalette()
//
(:test)
function testPaletteCompleteness(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var palette = $.FaceLogic.getRequiredPalette();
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

    // 1. Test Ring Arc
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.5, $.Toybox.Graphics.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.lastStart, 200);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 270.0);

    // 2. Test Heart Icon (2 lobes + 1 triangle polygon)
    $.FaceRenderer.drawHeartIcon(mockDc as $.Toybox.Graphics.Dc, $.Toybox.Graphics.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonCalls, 1);

    // 3. Test Tight Text
    var widths = [10, 10, 10] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var charX = [100, 110, 120] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var chars = ["1", "2", "3"] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;
    $.FaceRenderer.drawCachedTightText(mockDc as $.Toybox.Graphics.Dc, :mockFont as $.Toybox.Graphics.FontDefinition, chars, charX, widths, 30);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems.size(), 3);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems[0], "1");
    return true;
}

//
// Verify full static render pass (background clear, rings, and heart icon)
//
(:test)
function testAlwaysOnStaticUI(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    var mockDc = new MockDc();

    view.data.batteryRatio = 0.5;
    view.data.stepRatio = 0.5;
    view.renderStatic(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(mockDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonCalls, 1);
    return true;
}

//
// Verify that ring arc clamping prevents out-of-bounds spans
//
(:test)
function testRingArcClamping(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();

    // Ratio > 1.0 clamps to 1.0 (ARC_END = 340)
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 1.5, $.Toybox.Graphics.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 340.0);

    // Ratio <= 0 does not draw
    mockDc.drawArcCalls = 0;
    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, 0.0, $.Toybox.Graphics.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);

    $.FaceRenderer.drawRingArc(mockDc as $.Toybox.Graphics.Dc, 100, -0.5, $.Toybox.Graphics.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 0);
    return true;
}
