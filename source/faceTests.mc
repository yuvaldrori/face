//
// faceTests.mc
// Unit test suite for FaceLogic, FaceRenderer, FaceComplications, FaceView, FaceDelegate, FaceApp, and LayoutGenerated
//

import Toybox.Test;
import Toybox.Lang;
import Toybox.Graphics;
import Toybox.WatchUi;
import Toybox.Weather;

//
// Mock DC with per-call recording of colors, geometry, pen widths, fonts, and anti-alias state
//
(:test)
class MockDc extends $.Toybox.Lang.Object {
    var drawArcCalls as $.Toybox.Lang.Number = 0;
    var drawCircleCalls as $.Toybox.Lang.Number = 0;
    var setAntiAliasCalls as $.Toybox.Lang.Number = 0;
    var getTextWidthCalls as $.Toybox.Lang.Number = 0;
    var setClipCalls as $.Toybox.Lang.Number = 0;
    var clearClipCalls as $.Toybox.Lang.Number = 0;
    var fillRectangleCalls as $.Toybox.Lang.Number = 0;
    var drawRectangleCalls as $.Toybox.Lang.Number = 0;
    var fillCircleCalls as $.Toybox.Lang.Number = 0;
    var fillPolygonCalls as $.Toybox.Lang.Number = 0;
    var drawBitmapCalls as $.Toybox.Lang.Number = 0;

    var lastDirection as $.Toybox.Graphics.ArcDirection = $.Toybox.Graphics.ARC_COUNTER_CLOCKWISE;
    var lastX as $.Toybox.Lang.Number = 0;
    var lastY as $.Toybox.Lang.Number = 0;
    var lastR as $.Toybox.Lang.Number = 0;
    var lastPenWidth as $.Toybox.Lang.Number = 0;
    var lastStart as $.Toybox.Lang.Number = 0;
    var lastEnd as $.Toybox.Lang.Number = 0;
    var lastRectX as $.Toybox.Lang.Number = 0;
    var lastRectY as $.Toybox.Lang.Number = 0;
    var lastRectW as $.Toybox.Lang.Number = 0;
    var lastRectH as $.Toybox.Lang.Number = 0;
    var lastFgColor as $.Toybox.Graphics.ColorValue = $.Toybox.Graphics.COLOR_BLACK;
    var lastBgColor as $.Toybox.Graphics.ColorValue = $.Toybox.Graphics.COLOR_BLACK;
    var lastAntiAliasState as $.Toybox.Lang.Boolean = false;

    var setColorFg as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var setColorBg as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var antiAliasStates as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;

    var drawTextItems as $.Toybox.Lang.Array<$.Toybox.Lang.String> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;
    var drawTextX as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var drawTextY as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var drawTextJustifications as $.Toybox.Lang.Array<$.Toybox.Graphics.TextJustification> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.TextJustification>;
    var drawTextFonts as $.Toybox.Lang.Array<$.Toybox.Graphics.FontType> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.FontType>;
    var drawTextFgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var drawTextBgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var drawTextAntiAlias as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;

    var fillRectX as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillRectY as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillRectW as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillRectH as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillRectFgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var fillRectBgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var fillRectAntiAlias as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;

    var drawRectFgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var drawRectBgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var drawRectPenWidths as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var drawRectAntiAlias as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;

    var fillCircleX as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillCircleY as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillCircleR as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var fillCircleFgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var fillCircleBgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;

    var fillPolygonPts as $.Toybox.Lang.Array<$.Toybox.Lang.Array<$.Toybox.Lang.Array<$.Toybox.Lang.Number>>> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Array<$.Toybox.Lang.Array<$.Toybox.Lang.Number>>>;
    var fillPolygonFgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;
    var fillPolygonBgColors as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue> = [] as $.Toybox.Lang.Array<$.Toybox.Graphics.ColorValue>;

    var drawBitmapX as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var drawBitmapY as $.Toybox.Lang.Array<$.Toybox.Lang.Number> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var drawBitmapAntiAlias as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean> = [] as $.Toybox.Lang.Array<$.Toybox.Lang.Boolean>;

    function getTextWidthInPixels(text as $.Toybox.Lang.String, font as $.Toybox.Graphics.FontType) as $.Toybox.Lang.Number {
        getTextWidthCalls++;
        if (text.length() == 1) {
            var ch = text.toCharArray()[0].toNumber();
            if (ch >= 48 && ch <= 57) {
                return 30 + ((ch - 48) * 2);
            }
        }
        return text.length() * 10;
    }

    function getFontHeight(font as $.Toybox.Graphics.FontType) as $.Toybox.Lang.Number {
        return 30;
    }

    function drawText(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, font as $.Toybox.Graphics.FontType, text as $.Toybox.Lang.String, justification as $.Toybox.Graphics.TextJustification) as Void {
        drawTextItems.add(text);
        drawTextX.add(x.toNumber());
        drawTextY.add(y.toNumber());
        drawTextJustifications.add(justification);
        drawTextFonts.add(font);
        drawTextFgColors.add(lastFgColor);
        drawTextBgColors.add(lastBgColor);
        drawTextAntiAlias.add(lastAntiAliasState);
    }

    function drawBitmap(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, bitmap as $.Toybox.Graphics.BitmapType) as Void {
        drawBitmapCalls++;
        drawBitmapX.add(x.toNumber());
        drawBitmapY.add(y.toNumber());
        drawBitmapAntiAlias.add(lastAntiAliasState);
    }

    function drawArc(x as $.Toybox.Lang.Number, y as $.Toybox.Lang.Number, r as $.Toybox.Lang.Number, d as $.Toybox.Graphics.ArcDirection, s as $.Toybox.Lang.Numeric, e as $.Toybox.Lang.Numeric) as Void {
        drawArcCalls++;
        lastX = x;
        lastY = y;
        lastR = r;
        lastDirection = d;
        lastStart = s.toNumber();
        lastEnd = e.toNumber();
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
        setColorFg.add(f);
        setColorBg.add(b);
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

    function drawRectangle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, w as $.Toybox.Lang.Numeric, h as $.Toybox.Lang.Numeric) as Void {
        drawRectangleCalls++;
        lastRectX = x.toNumber();
        lastRectY = y.toNumber();
        lastRectW = w.toNumber();
        lastRectH = h.toNumber();
        drawRectFgColors.add(lastFgColor);
        drawRectBgColors.add(lastBgColor);
        drawRectPenWidths.add(lastPenWidth);
        drawRectAntiAlias.add(lastAntiAliasState);
    }

    function fillCircle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, r as $.Toybox.Lang.Numeric) as Void {
        fillCircleCalls++;
        fillCircleX.add(x.toNumber());
        fillCircleY.add(y.toNumber());
        fillCircleR.add(r.toNumber());
        fillCircleFgColors.add(lastFgColor);
        fillCircleBgColors.add(lastBgColor);
    }

    function fillRectangle(x as $.Toybox.Lang.Numeric, y as $.Toybox.Lang.Numeric, w as $.Toybox.Lang.Numeric, h as $.Toybox.Lang.Numeric) as Void {
        fillRectangleCalls++;
        fillRectX.add(x.toNumber());
        fillRectY.add(y.toNumber());
        fillRectW.add(w.toNumber());
        fillRectH.add(h.toNumber());
        fillRectFgColors.add(lastFgColor);
        fillRectBgColors.add(lastBgColor);
        fillRectAntiAlias.add(lastAntiAliasState);
    }

    function fillPolygon(pts as $.Toybox.Lang.Array<$.Toybox.Lang.Array<$.Toybox.Lang.Number>>) as Void {
        fillPolygonCalls++;
        fillPolygonPts.add(pts);
        fillPolygonFgColors.add(lastFgColor);
        fillPolygonBgColors.add(lastBgColor);
    }
}

//
// Minimal ClickEvent double for testing FaceDelegate.onPress()
//
(:test)
class MockClickEvent extends $.Toybox.Lang.Object {
    private var _coords as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;

    function initialize(x as $.Toybox.Lang.Number, y as $.Toybox.Lang.Number) {
        Object.initialize();
        _coords = [x, y] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    }

    function getCoordinates() as $.Toybox.Lang.Array<$.Toybox.Lang.Number> {
        return _coords;
    }
}

//
// Minimal Complication double for testing primary complication startup paths
//
(:test)
class MockComplication extends $.Toybox.Lang.Object {
    public var value as $.Toybox.Lang.Object?;

    function initialize(val as $.Toybox.Lang.Object?) {
        Object.initialize();
        value = val;
    }
}

//
// FaceView subclass to verify static buffer cache reuse and null-buffer fallback
//
(:test)
class CountingFaceView extends $.FaceView {
    var renderStaticCalls as $.Toybox.Lang.Number = 0;
    var simulateNullBuffer as $.Toybox.Lang.Boolean = false;

    function initialize() {
        FaceView.initialize();
    }

    public function initializeStaticBuffer() as $.Toybox.Graphics.BufferedBitmap? {
        if (simulateNullBuffer) {
            return null;
        }
        return FaceView.initializeStaticBuffer();
    }

    public function renderStatic(dc as $.Toybox.Graphics.Dc) as Void {
        renderStaticCalls++;
        FaceView.renderStatic(dc);
    }
}

//
// FaceComplications subclass with controllable timer, weather fallback, and step goal seams
//
(:test)
class TestableFaceComplications extends $.FaceComplications {
    var hideWeatherCondComplication as $.Toybox.Lang.Boolean = false;
    var mockWeatherCondComplication as $.Toybox.Complications.Complication? = null;
    var mockTimerMs as $.Toybox.Lang.Number = 1000;
    var mockFallbackCondition as $.Toybox.Lang.Object? = null;
    var fallbackFetchCalls as $.Toybox.Lang.Number = 0;
    var mockTodayKey as $.Toybox.Lang.Number = 100;
    var mockStepGoal as $.Toybox.Lang.Number? = 10000;
    var stepGoalFetchCalls as $.Toybox.Lang.Number = 0;

    function initialize() {
        FaceComplications.initialize();
    }

    protected function safeGetComplication(id as $.Toybox.Complications.Id) as $.Toybox.Complications.Complication? {
        if (hideWeatherCondComplication && id.equals(idWeatherCond)) {
            return null;
        }
        if (mockWeatherCondComplication != null && id.equals(idWeatherCond)) {
            return mockWeatherCondComplication;
        }
        return FaceComplications.safeGetComplication(id);
    }

    protected function getTimerMs() as $.Toybox.Lang.Number {
        return mockTimerMs;
    }

    protected function fetchFallbackWeatherCondition() as $.Toybox.Lang.Object? {
        fallbackFetchCalls++;
        return mockFallbackCondition;
    }

    protected function getTodayKey() as $.Toybox.Lang.Number {
        return mockTodayKey;
    }

    protected function fetchStepGoal() as $.Toybox.Lang.Number? {
        stepGoalFetchCalls++;
        return mockStepGoal;
    }
}

//
// Verify that generated layout geometry satisfies screen, ring, icon, and chord invariants
//
(:test)
function testLayoutBoundaries(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    $.Toybox.Test.assertEqual($.LayoutGenerated.CX, $.LayoutGenerated.WIDTH / 2);
    $.Toybox.Test.assertEqual($.LayoutGenerated.CY, $.LayoutGenerated.HEIGHT / 2);
    $.Toybox.Test.assertEqual($.LayoutGenerated.RING_STEPS_R + ($.LayoutGenerated.RING_WIDTH / 2), $.LayoutGenerated.SCREEN_R);
    $.Toybox.Test.assertEqual($.LayoutGenerated.ARC_START, 90);
    $.Toybox.Test.assertEqual($.LayoutGenerated.ARC_SPAN, 360);
    $.Toybox.Test.assert($.LayoutGenerated.Y_TIME > 0 && $.LayoutGenerated.Y_TIME + $.LayoutGenerated.HUGE_FONT_SIZE < $.LayoutGenerated.HEIGHT);

    // Top row: HR pushed left (smaller heart, no overlap with HR text), Battery glyph LEFT of days
    var heartWidth = $.LayoutGenerated.HEART_POLY[1][0] - $.LayoutGenerated.HEART_POLY[0][0];
    $.Toybox.Test.assert(heartWidth <= 20);
    $.Toybox.Test.assert($.LayoutGenerated.HEART_POLY[1][0] < $.LayoutGenerated.HR_TEXT_X);
    $.Toybox.Test.assert($.LayoutGenerated.HR_LEFT < $.LayoutGenerated.CX);
    $.Toybox.Test.assert($.LayoutGenerated.HR_TEXT_X < $.LayoutGenerated.CX);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_BODY_X < $.LayoutGenerated.BATT_ICON_RIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_ICON_RIGHT < $.LayoutGenerated.BATT_TEXT_X);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_TEXT_X < $.LayoutGenerated.BATT_GROUP_RIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.HR_TEXT_X < $.LayoutGenerated.BATT_BODY_X);
    $.Toybox.Test.assertEqual($.LayoutGenerated.BATT_BODY_X + $.LayoutGenerated.BATT_BODY_W, $.LayoutGenerated.BATT_ICON_RIGHT);

    // Battery nub sits flush atop body and horizontally centered
    $.Toybox.Test.assertEqual($.LayoutGenerated.BATT_NUB_Y + $.LayoutGenerated.BATT_NUB_H, $.LayoutGenerated.BATT_BODY_Y);
    $.Toybox.Test.assertEqual(
        $.LayoutGenerated.BATT_NUB_X - $.LayoutGenerated.BATT_BODY_X,
        ($.LayoutGenerated.BATT_BODY_X + $.LayoutGenerated.BATT_BODY_W) - ($.LayoutGenerated.BATT_NUB_X + $.LayoutGenerated.BATT_NUB_W)
    );

    // Radial clearance inside steps ring inner radius
    var stepsInnerR = $.LayoutGenerated.RING_STEPS_R - ($.LayoutGenerated.RING_WIDTH / 2);
    var heartLobeDx = $.LayoutGenerated.CX - $.LayoutGenerated.HEART_LOBE_L_X;
    var heartLobeDy = $.LayoutGenerated.CY - $.LayoutGenerated.HEART_LOBE_Y;
    var heartMaxR = stepsInnerR - $.LayoutGenerated.HEART_LOBE_R;
    $.Toybox.Test.assert(heartLobeDx * heartLobeDx + heartLobeDy * heartLobeDy <= heartMaxR * heartMaxR);

    var battRightDx = $.LayoutGenerated.BATT_GROUP_RIGHT - $.LayoutGenerated.CX;
    var battTopDy = $.LayoutGenerated.CY - $.LayoutGenerated.BATT_NUB_Y;
    $.Toybox.Test.assert(battRightDx * battRightDx + battTopDy * battTopDy <= stepsInnerR * stepsInnerR);

    // Battery fill bar sits strictly inside battery body outline
    $.Toybox.Test.assert($.LayoutGenerated.BATT_FILL_X > $.LayoutGenerated.BATT_BODY_X);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_FILL_X + $.LayoutGenerated.BATT_FILL_W < $.LayoutGenerated.BATT_ICON_RIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_FILL_BOTTOM - $.LayoutGenerated.BATT_FILL_MAX_H > $.LayoutGenerated.BATT_BODY_Y);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_FILL_BOTTOM < $.LayoutGenerated.BATT_BODY_Y + $.LayoutGenerated.BATT_BODY_H);

    // Bottom weather single-line & two-line chord limits and vertical coordinates
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_MAX_W > 100);
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_LINE1_MAX_W > $.LayoutGenerated.WEATHER_MAX_W);
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_LINE1_BEZEL_MAX_W > $.LayoutGenerated.WEATHER_LINE1_MAX_W);
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_LINE1_BEZEL_MAX_W < $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_LINE2_MAX_W > 80);
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_LINE2_BEZEL_MAX_W > $.LayoutGenerated.WEATHER_LINE2_MAX_W);
    $.Toybox.Test.assert($.LayoutGenerated.WEATHER_LINE2_BEZEL_MAX_W < $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assert($.LayoutGenerated.Y_WEATHER_LINE1 < $.LayoutGenerated.Y_WEATHER);
    $.Toybox.Test.assert($.LayoutGenerated.Y_WEATHER_LINE1 < $.LayoutGenerated.Y_WEATHER_LINE2);
    $.Toybox.Test.assert($.LayoutGenerated.Y_WEATHER_LINE2 + 32 <= $.LayoutGenerated.HEIGHT);

    // Clock shifted up for 2-line weather breathing room while keeping comfortable HR gap
    var hrInkBottom = $.LayoutGenerated.Y_HR + 6 + 18;
    var timeInkTop = $.LayoutGenerated.Y_TIME + 33;
    var timeInkBottom = timeInkTop + 111 - 1;
    var w1InkTop = $.LayoutGenerated.Y_WEATHER_LINE1 + 6;
    $.Toybox.Test.assert(timeInkTop < $.LayoutGenerated.CY - 55);
    $.Toybox.Test.assert(timeInkTop - hrInkBottom - 1 >= 8);
    $.Toybox.Test.assert(w1InkTop - timeInkBottom - 1 >= 6);

    // Verify circular chord containment at weather ink bottoms (small_ink_top=6, small_ink_h=19)
    var w0Half = $.LayoutGenerated.WEATHER_MAX_W / 2;
    var w0Dy = ($.LayoutGenerated.Y_WEATHER + 6 + 18) - $.LayoutGenerated.CY;
    $.Toybox.Test.assert(w0Half * w0Half + w0Dy * w0Dy <= stepsInnerR * stepsInnerR);

    var w1Half = $.LayoutGenerated.WEATHER_LINE1_MAX_W / 2;
    var w1Dy = ($.LayoutGenerated.Y_WEATHER_LINE1 + 6 + 18) - $.LayoutGenerated.CY;
    $.Toybox.Test.assert(w1Half * w1Half + w1Dy * w1Dy <= stepsInnerR * stepsInnerR);

    var w2Half = $.LayoutGenerated.WEATHER_LINE2_MAX_W / 2;
    var w2Dy = ($.LayoutGenerated.Y_WEATHER_LINE2 + 6 + 18) - $.LayoutGenerated.CY;
    $.Toybox.Test.assert(w2Half * w2Half + w2Dy * w2Dy <= stepsInnerR * stepsInnerR);

    var wBezelHalf = $.LayoutGenerated.WEATHER_LINE1_BEZEL_MAX_W / 2;
    $.Toybox.Test.assert(wBezelHalf * wBezelHalf + w1Dy * w1Dy <= $.LayoutGenerated.SCREEN_R * $.LayoutGenerated.SCREEN_R);
    var w2BezelHalf = $.LayoutGenerated.WEATHER_LINE2_BEZEL_MAX_W / 2;
    $.Toybox.Test.assert(w2BezelHalf * w2BezelHalf + w2Dy * w2Dy <= $.LayoutGenerated.SCREEN_R * $.LayoutGenerated.SCREEN_R);
    return true;
}

//
// Verify touch target hitbox sanity, bounds, exact adjacency, visual containment, and non-overlap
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

    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_BATT_W > 20);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_BATT_H > 20);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_BATT_X2 - $.LayoutGenerated.TOUCH_BATT_X1, $.LayoutGenerated.TOUCH_BATT_W);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_BATT_Y2 - $.LayoutGenerated.TOUCH_BATT_Y1, $.LayoutGenerated.TOUCH_BATT_H);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_BATT_X1 >= 0 && $.LayoutGenerated.TOUCH_BATT_X2 <= $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_BATT_Y1 >= 0 && $.LayoutGenerated.TOUCH_BATT_Y2 <= $.LayoutGenerated.HEIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_BATT_X1 <= $.LayoutGenerated.BATT_BODY_X);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_TEXT_X <= $.LayoutGenerated.TOUCH_BATT_X2);
    $.Toybox.Test.assert($.LayoutGenerated.BATT_GROUP_RIGHT <= $.LayoutGenerated.TOUCH_BATT_X2);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_BATT_Y1, $.LayoutGenerated.TOUCH_HR_Y1);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_BATT_Y2, $.LayoutGenerated.TOUCH_HR_Y2);
    // Exact zero-gap split assumed by testDelegateHitboxes adjacency assertions
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_HR_X2 + 1, $.LayoutGenerated.TOUCH_BATT_X1);

    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_W > 20);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_W >= $.LayoutGenerated.WEATHER_LINE1_BEZEL_MAX_W);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_H > 20);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_TEMP_X2 - $.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_W);
    $.Toybox.Test.assertEqual($.LayoutGenerated.TOUCH_TEMP_Y2 - $.LayoutGenerated.TOUCH_TEMP_Y1, $.LayoutGenerated.TOUCH_TEMP_H);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_X1 >= 0 && $.LayoutGenerated.TOUCH_TEMP_X2 <= $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_Y1 >= 0 && $.LayoutGenerated.TOUCH_TEMP_Y2 <= $.LayoutGenerated.HEIGHT);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_X1 <= $.LayoutGenerated.CX && $.LayoutGenerated.CX <= $.LayoutGenerated.TOUCH_TEMP_X2);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_Y1 <= $.LayoutGenerated.Y_WEATHER && $.LayoutGenerated.Y_WEATHER <= $.LayoutGenerated.TOUCH_TEMP_Y2);
    // Two-line weather ink (small_ink_top=6, small_ink_h=19) contained in TOUCH_TEMP vertical range
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_Y1 <= $.LayoutGenerated.Y_WEATHER_LINE1 + 6);
    $.Toybox.Test.assert($.LayoutGenerated.Y_WEATHER_LINE2 + 6 + 18 <= $.LayoutGenerated.TOUCH_TEMP_Y2);

    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_HR_Y2 < $.LayoutGenerated.TOUCH_TEMP_Y1);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_BATT_Y2 < $.LayoutGenerated.TOUCH_TEMP_Y1);
    $.Toybox.Test.assert($.LayoutGenerated.TOUCH_TEMP_Y2 <= $.LayoutGenerated.HEIGHT - 20);
    return true;
}

//
// Verify ratio calculation, clamping, normalization, fill scaling, and sweep quantization
//
(:test)
function testStepRatio(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var nanVal = $.Toybox.Math.sqrt(-1.0).toFloat();
    $.Toybox.Test.assert(nanVal != nanVal);

    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(0, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, 10000), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(10000, 10000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(15000, 10000), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(null, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(-100, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(nanVal, 10000), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, 0), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, -1000), 0.5);
    $.Toybox.Test.assertEqual($.FaceLogic.getStepRatio(5000, null), 0.5);

    // Battery percentage ratio clamping (including fractional 19.9% and NaN)
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(0), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(19), 0.19);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(19.9), 0.199);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(20), 0.20);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(80), 0.8);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(100), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(120), 1.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(-5), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(null), 0.0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryRatio(nanVal), 0.0);

    // Battery glyph vertical fill height [0, BATT_FILL_MAX_H == 13]
    $.Toybox.Test.assertEqual($.LayoutGenerated.BATT_FILL_MAX_H, 13);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(-0.1), 0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(0.0), 0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(nanVal), 0);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(0.01), 1);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(0.15), 2);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(0.5), 7);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(0.99), 13);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(1.0), 13);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryFillHeight(1.5), 13);

    // Garmin COMPLICATION_TYPE_STEPS quirk: Float/Double values >=10k are scaled in thousands
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(0) == 0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(9999) == 9999);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(0.0) == 0.0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(10.0) == 10000.0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(12.5) == 12500.0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(-5.0) == -5000.0);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(10.0d) == 10000.0d);
    $.Toybox.Test.assert($.FaceLogic.normalizeComplicationSteps(null) == null);
    var normNan = $.FaceLogic.normalizeComplicationSteps(nanVal);
    $.Toybox.Test.assert(normNan != null && normNan != normNan);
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
    $.Toybox.Test.assertEqual($.FaceLogic.getArcSweepDegrees(nanVal), 0);
    return true;
}

//
// Regression Test: Verify COLOR_TRANSPARENT is active on EVERY drawText and battery glyph call in renderDynamicUI
//
(:test)
function testTransparencyRegression(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    view.data.hrStr = "72";
    view.data.battStr = "5d";
    view.data.updateBatteryPercent(50.0);

    var mockDc = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 7);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLEAR);
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.drawTextBgColors.size(), 7);
    for (var i = 0; i < mockDc.drawTextBgColors.size(); i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }
    $.Toybox.Test.assertEqual(mockDc.drawRectBgColors.size(), 1);
    $.Toybox.Test.assertEqual(mockDc.drawRectBgColors[0], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(mockDc.fillRectBgColors.size(), 2);
    for (var i = 0; i < mockDc.fillRectBgColors.size(); i++) {
        $.Toybox.Test.assertEqual(mockDc.fillRectBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }

    var twoLineDc = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS);
    view.renderDynamicUI(twoLineDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(twoLineDc.drawTextBgColors.size(), 8);
    for (var i = 0; i < twoLineDc.drawTextBgColors.size(); i++) {
        $.Toybox.Test.assertEqual(twoLineDc.drawTextBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }
    $.Toybox.Test.assertEqual(twoLineDc.drawRectBgColors.size(), 1);
    $.Toybox.Test.assertEqual(twoLineDc.drawRectBgColors[0], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(twoLineDc.fillRectBgColors.size(), 2);
    for (var i = 0; i < twoLineDc.fillRectBgColors.size(); i++) {
        $.Toybox.Test.assertEqual(twoLineDc.fillRectBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }
    return true;
}

//
// Regression Test: Verify AA state, foreground colors, fonts, text, and battery glyph wiring in renderDynamicUI
//
(:test)
function testMainDcSmoothness(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    view.data.hrStr = "72";
    view.data.battStr = "5d";
    view.data.updateBatteryPercent(15.0);
    view.data.updateComplicationValue(view.data.idWeatherTemp, 7);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLEAR);

    var mockDc = new MockDc();
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.setAntiAliasCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[0], true);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[1], false);

    $.Toybox.Test.assertEqual(mockDc.drawTextItems.size(), 7);
    var expectedItems = ["1", "0", "4", "1", "72", "5d", "7° Clear"];
    for (var i = 0; i < 7; i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextItems[i], expectedItems[i]);
        $.Toybox.Test.assertEqual(mockDc.drawTextFgColors[i], $.FaceLogic.COLOR_WHITE);
    }
    for (var i = 0; i < 4; i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextAntiAlias[i], true);
        $.Toybox.Test.assertEqual(mockDc.drawTextY[i], $.LayoutGenerated.Y_TIME);
        $.Toybox.Test.assertEqual(mockDc.drawTextJustifications[i], $.Toybox.Graphics.TEXT_JUSTIFY_LEFT);
    }
    for (var i = 4; i < 7; i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextAntiAlias[i], false);
        $.Toybox.Test.assertEqual(mockDc.drawTextFonts[i], $.Toybox.Graphics.FONT_SMALL);
    }

    // HR (4), Battery days (5), Weather (6) alignment
    $.Toybox.Test.assertEqual(mockDc.drawTextY[4], $.LayoutGenerated.Y_HR);
    $.Toybox.Test.assertEqual(mockDc.drawTextY[5], $.LayoutGenerated.Y_HR);
    $.Toybox.Test.assertEqual(mockDc.drawTextX[4], $.LayoutGenerated.HR_TEXT_X);
    $.Toybox.Test.assertEqual(mockDc.drawTextX[5], $.LayoutGenerated.BATT_TEXT_X);
    $.Toybox.Test.assertEqual(mockDc.drawTextJustifications[4], $.Toybox.Graphics.TEXT_JUSTIFY_LEFT);
    $.Toybox.Test.assertEqual(mockDc.drawTextJustifications[5], $.Toybox.Graphics.TEXT_JUSTIFY_LEFT);
    $.Toybox.Test.assert(mockDc.drawTextX[4] < mockDc.drawTextX[5]);
    $.Toybox.Test.assertEqual(mockDc.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(mockDc.drawTextY[6], $.LayoutGenerated.Y_WEATHER);
    $.Toybox.Test.assertEqual(mockDc.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);

    // Battery glyph outline + nub + red fill at 15%, all with AA disabled
    $.Toybox.Test.assertEqual(mockDc.drawRectangleCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawRectAntiAlias[0], false);
    $.Toybox.Test.assertEqual(mockDc.fillRectangleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillRectAntiAlias[0], false);
    $.Toybox.Test.assertEqual(mockDc.fillRectAntiAlias[1], false);
    $.Toybox.Test.assertEqual(mockDc.fillRectFgColors[0], $.FaceLogic.COLOR_WHITE);
    $.Toybox.Test.assertEqual(mockDc.fillRectFgColors[1], $.FaceLogic.COLOR_RED);

    // Green fill at 80%
    view.data.updateBatteryPercent(80.0);
    var greenDc = new MockDc();
    view.renderDynamicUI(greenDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(greenDc.fillRectangleCalls, 2);
    $.Toybox.Test.assertEqual(greenDc.fillRectFgColors[1], $.FaceLogic.COLOR_GREEN);

    // Empty (nub only) at 0%
    view.data.updateBatteryPercent(0.0);
    var emptyDc = new MockDc();
    view.renderDynamicUI(emptyDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(emptyDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(emptyDc.drawRectangleCalls, 1);
    return true;
}

//
// Verify bottom weather always uses FONT_SMALL and renders static pre-split 1-line, 2-line, and 2->1 transitions
//
(:test)
function testWeatherLineWrapping(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();

    // Case 1: Short weather fits on 1 line at Y_WEATHER in FONT_SMALL
    var dc1 = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 7);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLEAR);
    view.renderDynamicUI(dc1 as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc1.drawTextItems.size(), 7);
    $.Toybox.Test.assertEqual(dc1.drawTextItems[6], "7° Clear");
    $.Toybox.Test.assertEqual(dc1.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc1.drawTextY[6], $.LayoutGenerated.Y_WEATHER);
    $.Toybox.Test.assertEqual(dc1.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc1.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc1.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc1.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);

    // Case 2: Long combined string with short single-word condition splits into (temp, cond)
    var dc2 = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, -10);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_HURRICANE);
    view.renderDynamicUI(dc2 as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc2.drawTextItems.size(), 8);
    $.Toybox.Test.assertEqual(dc2.drawTextItems[6], "-10°");
    $.Toybox.Test.assertEqual(dc2.drawTextItems[7], "Hurricane");
    for (var i = 6; i < 8; i++) {
        $.Toybox.Test.assertEqual(dc2.drawTextX[i], $.LayoutGenerated.CX);
        $.Toybox.Test.assertEqual(dc2.drawTextJustifications[i], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
        $.Toybox.Test.assertEqual(dc2.drawTextFonts[i], $.Toybox.Graphics.FONT_SMALL);
        $.Toybox.Test.assertEqual(dc2.drawTextAntiAlias[i], false);
        $.Toybox.Test.assertEqual(dc2.drawTextBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }
    $.Toybox.Test.assertEqual(dc2.drawTextY[6], $.LayoutGenerated.Y_WEATHER_LINE1);
    $.Toybox.Test.assertEqual(dc2.drawTextY[7], $.LayoutGenerated.Y_WEATHER_LINE2);

    // Case 3: Static split keeps Line 1 inside steps ring: ("23° Chance of", "rain snow")
    var dc3 = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CHANCE_OF_RAIN_SNOW);
    view.renderDynamicUI(dc3 as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc3.drawTextItems.size(), 8);
    $.Toybox.Test.assertEqual(dc3.drawTextItems[6], "23° Chance of");
    $.Toybox.Test.assertEqual(dc3.drawTextItems[7], "rain snow");
    $.Toybox.Test.assertEqual(dc3.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc3.drawTextX[7], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc3.drawTextY[6], $.LayoutGenerated.Y_WEATHER_LINE1);
    $.Toybox.Test.assertEqual(dc3.drawTextY[7], $.LayoutGenerated.Y_WEATHER_LINE2);
    $.Toybox.Test.assertEqual(dc3.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc3.drawTextJustifications[7], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc3.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc3.drawTextFonts[7], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc3.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc3.drawTextAntiAlias[7], false);
    $.Toybox.Test.assertEqual(dc3.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(dc3.drawTextBgColors[7], $.Toybox.Graphics.COLOR_TRANSPARENT);

    // Case 4: Multi-word SDK condition ("Chance of thunderstorms") -> ("23° Chance of", "thunderstorms")
    var dc4 = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS);
    view.renderDynamicUI(dc4 as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc4.drawTextItems.size(), 8);
    $.Toybox.Test.assertEqual(dc4.drawTextItems[6], "23° Chance of");
    $.Toybox.Test.assertEqual(dc4.drawTextItems[7], "thunderstorms");
    $.Toybox.Test.assertEqual(dc4.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc4.drawTextX[7], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc4.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc4.drawTextJustifications[7], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);

    // Case 5: Longest multi-word SDK condition uses optimal static split (no greedy ring over-packing)
    var dc5 = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW);
    view.renderDynamicUI(dc5 as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc5.drawTextItems.size(), 8);
    $.Toybox.Test.assertEqual(dc5.drawTextItems[6], "23° Cloudy chance");
    $.Toybox.Test.assertEqual(dc5.drawTextItems[7], "of rain snow");
    $.Toybox.Test.assertEqual(dc5.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc5.drawTextX[7], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc5.drawTextY[6], $.LayoutGenerated.Y_WEATHER_LINE1);
    $.Toybox.Test.assertEqual(dc5.drawTextY[7], $.LayoutGenerated.Y_WEATHER_LINE2);
    $.Toybox.Test.assertEqual(dc5.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc5.drawTextJustifications[7], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc5.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc5.drawTextFonts[7], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc5.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc5.drawTextAntiAlias[7], false);
    $.Toybox.Test.assertEqual(dc5.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(dc5.drawTextBgColors[7], $.Toybox.Graphics.COLOR_TRANSPARENT);

    // Case 5b: "Cloudy chance of rain" uses optimal static split inside bezel with short Line 2
    var dc5b = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN);
    view.renderDynamicUI(dc5b as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc5b.drawTextItems.size(), 8);
    $.Toybox.Test.assertEqual(dc5b.drawTextItems[6], "23° Cloudy chance");
    $.Toybox.Test.assertEqual(dc5b.drawTextItems[7], "of rain");
    $.Toybox.Test.assertEqual(dc5b.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc5b.drawTextX[7], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc5b.drawTextY[6], $.LayoutGenerated.Y_WEATHER_LINE1);
    $.Toybox.Test.assertEqual(dc5b.drawTextY[7], $.LayoutGenerated.Y_WEATHER_LINE2);
    $.Toybox.Test.assertEqual(dc5b.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc5b.drawTextJustifications[7], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc5b.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc5b.drawTextFonts[7], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc5b.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc5b.drawTextAntiAlias[7], false);
    $.Toybox.Test.assertEqual(dc5b.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(dc5b.drawTextBgColors[7], $.Toybox.Graphics.COLOR_TRANSPARENT);

    // Case 6: Single-word condition wider than WEATHER_LINE2_MAX_W splits cleanly as (temp, cond)
    var dc6 = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_THUNDERSTORMS);
    view.renderDynamicUI(dc6 as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc6.drawTextItems.size(), 8);
    $.Toybox.Test.assertEqual(dc6.drawTextItems[6], "23°");
    $.Toybox.Test.assertEqual(dc6.drawTextItems[7], "Thunderstorms");
    $.Toybox.Test.assertEqual(dc6.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc6.drawTextX[7], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc6.drawTextY[6], $.LayoutGenerated.Y_WEATHER_LINE1);
    $.Toybox.Test.assertEqual(dc6.drawTextY[7], $.LayoutGenerated.Y_WEATHER_LINE2);
    $.Toybox.Test.assertEqual(dc6.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc6.drawTextJustifications[7], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc6.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc6.drawTextFonts[7], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc6.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc6.drawTextAntiAlias[7], false);
    $.Toybox.Test.assertEqual(dc6.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(dc6.drawTextBgColors[7], $.Toybox.Graphics.COLOR_TRANSPARENT);

    // Case 7a: Transition from 2-line back to short non-empty 1-line condition clears line 2
    var dc7a = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLEAR);
    view.renderDynamicUI(dc7a as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc7a.drawTextItems.size(), 7);
    $.Toybox.Test.assertEqual(dc7a.drawTextItems[6], "23° Clear");
    $.Toybox.Test.assertEqual(dc7a.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc7a.drawTextY[6], $.LayoutGenerated.Y_WEATHER);
    $.Toybox.Test.assertEqual(dc7a.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc7a.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc7a.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc7a.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);

    // Case 7b: Transition to CONDITION_UNKNOWN renders temp-only on 1 line
    var dc7b = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_UNKNOWN);
    view.renderDynamicUI(dc7b as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(dc7b.drawTextItems.size(), 7);
    $.Toybox.Test.assertEqual(dc7b.drawTextItems[6], "23°");
    $.Toybox.Test.assertEqual(dc7b.drawTextX[6], $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dc7b.drawTextY[6], $.LayoutGenerated.Y_WEATHER);
    $.Toybox.Test.assertEqual(dc7b.drawTextJustifications[6], $.Toybox.Graphics.TEXT_JUSTIFY_CENTER);
    $.Toybox.Test.assertEqual(dc7b.drawTextFonts[6], $.Toybox.Graphics.FONT_SMALL);
    $.Toybox.Test.assertEqual(dc7b.drawTextAntiAlias[6], false);
    $.Toybox.Test.assertEqual(dc7b.drawTextBgColors[6], $.Toybox.Graphics.COLOR_TRANSPARENT);
    return true;
}

//
// Verify off-screen static buffer allocation, dimensions, identity reuse, and recovery when null
//
(:test)
function testStaticBufferRecovery(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    view.staticBuffer = null;
    view.data.needsBackgroundRedraw = false;
    var buf1 = view.initializeStaticBuffer();
    $.Toybox.Test.assert(buf1 != null);
    var bmp1 = buf1 as $.Toybox.Graphics.BufferedBitmap;
    $.Toybox.Test.assertEqual(bmp1.getWidth(), $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assertEqual(bmp1.getHeight(), $.LayoutGenerated.HEIGHT);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, true);

    // Calling initializeStaticBuffer again when buffer is valid returns the same instance with no redraw flag
    view.data.needsBackgroundRedraw = false;
    var buf2 = view.initializeStaticBuffer();
    $.Toybox.Test.assert(buf2 == buf1);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    return true;
}

//
// Verify heart rate, temperature, battery days, and weather condition string formatting
//
(:test)
function testStringFormatting(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var nanVal = $.Toybox.Math.sqrt(-1.0).toFloat();

    // 1. Heart Rate (valid range 1..254)
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(1), "1");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(75), "75");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(254), "254");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(0), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(-1), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(255), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(256), "--");
    $.Toybox.Test.assertEqual($.FaceLogic.getHeartRateString(null), "--");

    // 2. Temperature (Celsius, rounded, NaN/Infinity-safe)
    var big = 1.0e38;
    var posInf = big * big;
    var negInf = -posInf;
    $.Toybox.Test.assert(posInf == posInf && posInf > 1.0e30 && negInf == negInf && negInf < -1.0e30);
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22), "22°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22.4), "22°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22.5), "23°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(22.8), "23°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-0.4), "0°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5), "-5°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5.4), "-5°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(-5.6), "-6°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(0), "0°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(null), "--°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(nanVal), "--°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(posInf), "--°");
    $.Toybox.Test.assertEqual($.FaceLogic.getTempString(negInf), "--°");

    // 3. Battery life in days (rounded integer + "d", rejects negative, NaN, and Infinity)
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(3), "3d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(5), "5d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(0), "0d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(3.4), "3d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(3.5), "4d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(3.6), "4d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(0.4), "0d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(0.6), "1d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(14.2), "14d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(-0.4), "--d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(-1.0), "--d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(null), "--d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(nanVal), "--d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(posInf), "--d");
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryDaysString(negInf), "--d");

    // 4. Pre-split weather condition tables (all 54 generated SDK entries) & helpers
    $.Toybox.Test.assertEqual($.WeatherGenerated.CONDITION_LINE1.size(), 54);
    $.Toybox.Test.assertEqual($.WeatherGenerated.CONDITION_LINE2.size(), 54);
    $.Toybox.Test.assertEqual($.WeatherGenerated.CONDITION_LINE1[$.Toybox.Weather.CONDITION_UNKNOWN], "");
    $.Toybox.Test.assertEqual($.WeatherGenerated.CONDITION_LINE2[$.Toybox.Weather.CONDITION_UNKNOWN], "");
    for (var i = 0; i < $.Toybox.Weather.CONDITION_UNKNOWN; i++) {
        $.Toybox.Test.assertEqual($.FaceLogic.isValidWeatherCondition(i), true);
        $.Toybox.Test.assert(
            $.WeatherGenerated.CONDITION_LINE1[i].length() > 0 ||
            $.WeatherGenerated.CONDITION_LINE2[i].length() > 0
        );
    }
    $.Toybox.Test.assertEqual($.FaceLogic.isValidWeatherCondition($.Toybox.Weather.CONDITION_UNKNOWN), false);
    $.Toybox.Test.assertEqual($.FaceLogic.isValidWeatherCondition(-1), false);
    $.Toybox.Test.assertEqual($.FaceLogic.isValidWeatherCondition(54), false);
    $.Toybox.Test.assertEqual($.FaceLogic.isValidWeatherCondition(999), false);
    $.Toybox.Test.assertEqual($.FaceLogic.isValidWeatherCondition(null), false);

    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("7°", $.Toybox.Weather.CONDITION_CLEAR), "7° Clear");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_CLEAR), "");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("23°", $.Toybox.Weather.CONDITION_THUNDERSTORMS), "23°");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_THUNDERSTORMS), "Thunderstorms");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("23°", $.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS), "23° Chance of");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS), "thunderstorms");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("7°", $.Toybox.Weather.CONDITION_LIGHT_RAIN), "7° Light rain");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_LIGHT_RAIN), "");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("23°", $.Toybox.Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN), "23° Cloudy chance");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN), "of rain");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("23°", $.Toybox.Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW), "23° Cloudy chance");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_CLOUDY_CHANCE_OF_RAIN_SNOW), "of rain snow");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("--°", $.Toybox.Weather.CONDITION_RAIN), "--° Rain");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("7°", $.Toybox.Weather.CONDITION_UNKNOWN), "7°");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2($.Toybox.Weather.CONDITION_UNKNOWN), "");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("7°", -1), "7°");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("7°", 54), "7°");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine1("--°", null), "--°");
    $.Toybox.Test.assertEqual($.FaceLogic.getWeatherLine2(null), "");
    return true;
}

//
// Verify width, hour-only invalidation, digit boundaries, and weather layout caching in renderDynamicUI
//
(:test)
function testWidthCacheInvalidation(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    var mockDc = new MockDc();
    view.data.updateComplicationValue(view.data.idWeatherTemp, 7);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLEAR);

    $.Toybox.Test.assertEqual(view.lastHour, -1);
    $.Toybox.Test.assertEqual(view.lastMin, -1);

    // 1. First render at 10:41 measures only digits "1"(32), "0"(30), "4"(38); weather makes 0 width calls
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(view.lastHour, 10);
    $.Toybox.Test.assertEqual(view.lastMin, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 3);

    // Verify positive totalW and exact per-digit X spacing with non-uniform widths [32, 30, 38, 32]
    var expectedTotalW = (32 + 30 + 38 + 32) + (3 * $.LayoutGenerated.TIME_TRACKING);
    $.Toybox.Test.assert(expectedTotalW > 0);
    $.Toybox.Test.assertEqual(view.timeWidths[0], 32);
    $.Toybox.Test.assertEqual(view.timeWidths[1], 30);
    $.Toybox.Test.assertEqual(view.timeWidths[2], 38);
    $.Toybox.Test.assertEqual(view.timeWidths[3], 32);
    $.Toybox.Test.assertEqual(view.timeCharX[0], $.LayoutGenerated.CX - (expectedTotalW / 2));
    for (var i = 1; i < 4; i++) {
        $.Toybox.Test.assert(view.timeCharX[i] > view.timeCharX[i - 1]);
        $.Toybox.Test.assertEqual(view.timeCharX[i] - view.timeCharX[i - 1], view.timeWidths[i - 1] + $.LayoutGenerated.TIME_TRACKING);
    }

    // 2. Repeat render at same minute reuses cached digit metrics
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 3);

    // 3. Minute change 10:41 -> 10:42 measures only new digit "2" (34)
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 42);
    $.Toybox.Test.assertEqual(view.lastHour, 10);
    $.Toybox.Test.assertEqual(view.lastMin, 42);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 4);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "1");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "4");
    $.Toybox.Test.assertEqual(view.timeWidths[3], 34);

    // 4. Leading-zero change 10:42 -> 04:02 hits cache for all digits (0 new width calls)
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 4, 2);
    $.Toybox.Test.assertEqual(view.lastHour, 4);
    $.Toybox.Test.assertEqual(view.lastMin, 2);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 4);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "4");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "2");

    // 5. Hour-ONLY change 04:02 -> 05:02 (same minute!) must invalidate cache and measure "5"
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 5, 2);
    $.Toybox.Test.assertEqual(view.lastHour, 5);
    $.Toybox.Test.assertEqual(view.lastMin, 2);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 5);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "5");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "2");
    $.Toybox.Test.assertEqual(view.timeWidths[1], 40);

    // 6. Midnight (00:00) and end-of-day (23:59) digit extraction
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 0, 0);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 5);
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "0");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "0");

    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 23, 59);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 7); // new digits "3", "9"
    $.Toybox.Test.assertEqual(view.timeCharStrings[0], "2");
    $.Toybox.Test.assertEqual(view.timeCharStrings[1], "3");
    $.Toybox.Test.assertEqual(view.timeCharStrings[2], "5");
    $.Toybox.Test.assertEqual(view.timeCharStrings[3], "9");

    // 7. onLayout loads vector font and invalidates lastHour/lastMin and _digitWidths cache
    view.onLayout(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.lastHour, -1);
    $.Toybox.Test.assertEqual(view.lastMin, -1);
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 10); // re-measures "1", "0", "4"

    // 8. Weather changes trigger ZERO runtime getTextWidthInPixels calls (pre-split statically)
    view.data.updateComplicationValue(view.data.idWeatherTemp, 23);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS);
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 10);
    view.renderDynamicUI(mockDc as $.Toybox.Graphics.Dc, 10, 41);
    $.Toybox.Test.assertEqual(mockDc.getTextWidthCalls, 10);
    return true;
}

//
// Verify Heart Polygon symmetry and alignment with heart lobes
//
(:test)
function testPolygonSanity(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var pts = $.LayoutGenerated.HEART_POLY;
    $.Toybox.Test.assertEqual(pts.size(), 3);
    $.Toybox.Test.assertEqual(pts[0][1], pts[1][1]);
    $.Toybox.Test.assert(pts[2][1] > pts[0][1]);
    $.Toybox.Test.assert(pts[0][0] < pts[2][0] && pts[2][0] < pts[1][0]);
    $.Toybox.Test.assertEqual(pts[0][0] + pts[1][0], 2 * pts[2][0]);
    // Alignment with heart lobes
    $.Toybox.Test.assertEqual(pts[0][0], $.LayoutGenerated.HEART_LOBE_L_X - $.LayoutGenerated.HEART_LOBE_R);
    $.Toybox.Test.assertEqual(pts[1][0], $.LayoutGenerated.HEART_LOBE_R_X + $.LayoutGenerated.HEART_LOBE_R);
    $.Toybox.Test.assert(pts[0][1] > $.LayoutGenerated.HEART_LOBE_Y);
    $.Toybox.Test.assertEqual(pts[2][0], ($.LayoutGenerated.HEART_LOBE_L_X + $.LayoutGenerated.HEART_LOBE_R_X) / 2);
    return true;
}

//
// Verify battery glyph color transitions (red strictly under 20% or NaN, green otherwise)
//
(:test)
function testBatteryColorLogic(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var nanRatio = $.Toybox.Math.sqrt(-1.0).toFloat();
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(-0.1), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.0), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.05), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.19), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.1999), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(nanRatio), $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.20), $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(0.21), $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(1.0), $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual($.FaceLogic.getBatteryColor(1.5), $.FaceLogic.COLOR_GREEN);
    return true;
}

//
// Verify complication state updates deterministically (including live battery/wake paths)
//
(:test)
function testComplicationUpdates(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var nanVal = $.Toybox.Math.sqrt(-1.0).toFloat();
    var big = 1.0e38;
    var posInf = big * big;
    var negInf = -posInf;
    var comps = new $.FaceComplications();
    comps.setStepGoalForTest(10000);
    comps.needsBackgroundRedraw = false;
    comps.updateBatteryPercent(0.0);
    comps.stepRatio = 0.0;
    comps.updateComplicationValue(comps.idHR, null);
    comps.battStr = $.FaceLogic.STR_BATT_DASHES;
    comps.tempPart = $.FaceLogic.STR_TEMP_DASHES;
    comps.weatherCond = null;
    comps.weatherLine1 = $.FaceLogic.STR_TEMP_DASHES;
    comps.weatherLine2 = "";

    // 1a. updateBatteryPercent() direct tests (precomputes fillH & color; never sets needsBackgroundRedraw)
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(80.0), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.8);
    $.Toybox.Test.assertEqual(comps.batteryFillH, 10);
    $.Toybox.Test.assertEqual(comps.batteryColor, $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(80.0), false);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(50l), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.5);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(75.0d), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.75);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(15.0), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.15);
    $.Toybox.Test.assertEqual(comps.batteryFillH, 2);
    $.Toybox.Test.assertEqual(comps.batteryColor, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(120.0), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 1.0);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(-5.0), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(0.0), false);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(50.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(nanVal), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(50.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(null), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(null), false);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent(50.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryPercent("bad"), true);
    $.Toybox.Test.assertEqual(comps.batteryRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 1b. updateBatteryDays() direct tests (never sets needsBackgroundRedraw)
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(5.2), true);
    $.Toybox.Test.assertEqual(comps.battStr, "5d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(5.4), false);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(3.0), true);
    $.Toybox.Test.assertEqual(comps.battStr, "3d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(null), true);
    $.Toybox.Test.assertEqual(comps.battStr, "--d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(null), false);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(4.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(-1), true);
    $.Toybox.Test.assertEqual(comps.battStr, "--d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(4.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays("bad"), true);
    $.Toybox.Test.assertEqual(comps.battStr, "--d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(4.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(nanVal), true);
    $.Toybox.Test.assertEqual(comps.battStr, "--d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(4.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(posInf), true);
    $.Toybox.Test.assertEqual(comps.battStr, "--d");
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(4.0), true);
    $.Toybox.Test.assertEqual(comps.updateBatteryDays(negInf), true);
    $.Toybox.Test.assertEqual(comps.battStr, "--d");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 1c. Live System.getSystemStats() battery paths never dirty static buffer
    comps.refreshBatteryStats();
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);
    comps.onComplicationChanged(comps.idBattery);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 2. Steps updates with deterministic goal = 10000
    var stepsId = comps.idSteps;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5000), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.5);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5000), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // Sub-degree change (5010 and 5011 both quantize to 180 deg) skips redraw; 5100 (183 deg) redraws
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5010), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5011), false);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5100), true);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    // Float steps >= 10,000 (10.0 -> 10,000 steps = 1.0 ratio)
    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 10.0), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, 1.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    comps.needsBackgroundRedraw = false;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, null), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.0);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, null), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, 5000), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(stepsId, "bad"), true);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.0);

    // 3. Heart rate updates (never trigger static redraw)
    comps.needsBackgroundRedraw = false;
    var hrId = comps.idHR;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 68), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "68");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 68), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72.8), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "72");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 255), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 70), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, -1), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 70), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 0), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, null), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, null), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, "invalid"), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, nanVal), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, posInf), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, 72), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(hrId, negInf), true);
    $.Toybox.Test.assertEqual(comps.hrStr, "--");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 4. Weather temperature + condition updates (never trigger static redraw)
    var tempId = comps.idWeatherTemp;
    var condId = comps.idWeatherCond;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 7.2), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 7.1), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_CLEAR);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7° Clear");
    $.Toybox.Test.assertEqual(comps.weatherLine2, "");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_RAIN), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7° Rain");
    $.Toybox.Test.assertEqual(comps.weatherLine2, "");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7° Chance of");
    $.Toybox.Test.assertEqual(comps.weatherLine2, "thunderstorms");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, -1), true);
    $.Toybox.Test.assert(comps.weatherCond == null);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7°");
    $.Toybox.Test.assertEqual(comps.weatherLine2, "");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, 999), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, nanVal), true);
    $.Toybox.Test.assert(comps.weatherCond == null);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "7°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, posInf), true);
    $.Toybox.Test.assert(comps.weatherCond == null);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, negInf), true);
    $.Toybox.Test.assert(comps.weatherCond == null);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, "bad"), true);
    $.Toybox.Test.assert(comps.weatherCond == null);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, $.Toybox.Weather.CONDITION_CLEAR), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, null), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "--° Clear");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(condId, null), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "--°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 19.6), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "20°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 20.1), false);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, nanVal), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "--°");
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, 18.0), true);
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(tempId, "bad"), true);
    $.Toybox.Test.assertEqual(comps.weatherLine1, "--°");
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 5. Unrecognized complication ID leaves all state fields untouched
    var unknownId = new $.Toybox.Complications.Id($.Toybox.Complications.COMPLICATION_TYPE_CALORIES);
    var prevHr = comps.hrStr;
    var prevStep = comps.stepRatio;
    var prevBatt = comps.batteryRatio;
    var prevBattStr = comps.battStr;
    var prevLine1 = comps.weatherLine1;
    var prevLine2 = comps.weatherLine2;
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(unknownId, 1234), false);
    $.Toybox.Test.assertEqual(comps.hrStr, prevHr);
    $.Toybox.Test.assertEqual(comps.stepRatio, prevStep);
    $.Toybox.Test.assertEqual(comps.batteryRatio, prevBatt);
    $.Toybox.Test.assertEqual(comps.battStr, prevBattStr);
    $.Toybox.Test.assertEqual(comps.weatherLine1, prevLine1);
    $.Toybox.Test.assertEqual(comps.weatherLine2, prevLine2);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, false);

    // 6. refreshFromComplications & refreshOnWake execute cleanly
    comps.weatherCond = null;
    comps.weatherLine1 = comps.tempPart;
    comps.weatherLine2 = "";
    comps.refreshFromComplications();
    comps.refreshOnWake();
    return true;
}

//
// Verify weather fallback stays active, throttles across negative/wraparound 32-bit timers, and yields to complication updates
//
(:test)
function testWeatherFallbackLifecycle(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var comps = new TestableFaceComplications();
    comps.hideWeatherCondComplication = true;
    comps.weatherCond = null;
    comps.weatherLine1 = comps.tempPart;
    comps.weatherLine2 = "";
    comps.mockTimerMs = 10000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_RAIN;
    comps.fallbackFetchCalls = 0;

    // Startup fallback fetch retrieves Rain
    comps.refreshFromComplications();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 1);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_RAIN);

    // After 15 min, wake MUST refresh fallback again (fallback must NOT disable itself)
    comps.mockTimerMs = 910000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_SNOW;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 2);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_SNOW);

    // Just under 15 min on positive timer is throttled
    comps.mockTimerMs = 910000 + 899999;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_CLEAR;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 2);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_SNOW);

    // Negative signed 32-bit timer (~24.85+ days uptime) must still throttle properly
    comps.mockTimerMs = -1000000000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_FOG;
    comps.refreshFromComplications();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 3);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_FOG);

    comps.mockTimerMs = -999700000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_HAIL;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 3);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_FOG);

    comps.mockTimerMs = -999100000;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 4);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_HAIL);

    // INT_MAX -> INT_MIN 32-bit wraparound must still throttle properly
    comps.mockTimerMs = 2147483000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_MIST;
    comps.refreshFromComplications();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 5);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_MIST);

    comps.mockTimerMs = -2147483296;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_SLEET;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 5);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_MIST);

    comps.mockTimerMs = -2146584296;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 6);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_SLEET);

    // Unknown complication value must NOT blank active fallback or disable fallback
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(comps.idWeatherCond, $.Toybox.Weather.CONDITION_UNKNOWN), false);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_SLEET);
    comps.mockTimerMs = -2145684296;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_WINDY;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 7);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_WINDY);

    // refreshFromComplications() with Complication(CONDITION_UNKNOWN) while fallback is active
    // must keep fallback enabled and run fallback fetch
    comps.hideWeatherCondComplication = false;
    comps.mockWeatherCondComplication = new MockComplication($.Toybox.Weather.CONDITION_UNKNOWN) as $.Toybox.Complications.Complication;
    comps.mockTimerMs = -2145684000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_HAZE;
    comps.refreshFromComplications();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 8);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_HAZE);
    comps.mockTimerMs = -2144784000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_WINDY;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 9);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_WINDY);
    comps.mockWeatherCondComplication = null;
    comps.hideWeatherCondComplication = true;

    // Fallback returning null clears stale weatherCond and weatherLine2 while keeping fallback active
    comps.mockTimerMs = -2143884000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_CHANCE_OF_THUNDERSTORMS;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 10);
    $.Toybox.Test.assertEqual(comps.weatherLine2, "thunderstorms");

    comps.mockTimerMs = -2142984000;
    comps.mockFallbackCondition = null;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 11);
    $.Toybox.Test.assert(comps.weatherCond == null);
    $.Toybox.Test.assertEqual(comps.weatherLine1, comps.tempPart);
    $.Toybox.Test.assertEqual(comps.weatherLine2, "");

    comps.mockTimerMs = -2142084000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_WINDY;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 12);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_WINDY);

    // Valid complication update (even matching current condition) DOES disable fallback
    $.Toybox.Test.assertEqual(comps.updateComplicationValue(comps.idWeatherCond, $.Toybox.Weather.CONDITION_WINDY), false);
    comps.mockTimerMs = -2141184000;
    comps.mockFallbackCondition = $.Toybox.Weather.CONDITION_RAIN;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.fallbackFetchCalls, 12);
    $.Toybox.Test.assert(comps.weatherCond == $.Toybox.Weather.CONDITION_WINDY);

    // Primary complication available at startup never invokes fallback on startup or wake
    var primaryComps = new TestableFaceComplications();
    primaryComps.mockWeatherCondComplication = new MockComplication($.Toybox.Weather.CONDITION_CLEAR) as $.Toybox.Complications.Complication;
    primaryComps.mockTimerMs = 10000;
    primaryComps.mockFallbackCondition = $.Toybox.Weather.CONDITION_RAIN;
    primaryComps.fallbackFetchCalls = 0;
    primaryComps.refreshFromComplications();
    $.Toybox.Test.assertEqual(primaryComps.fallbackFetchCalls, 0);
    $.Toybox.Test.assert(primaryComps.weatherCond == $.Toybox.Weather.CONDITION_CLEAR);
    primaryComps.mockTimerMs = 910000;
    primaryComps.refreshOnWake();
    $.Toybox.Test.assertEqual(primaryComps.fallbackFetchCalls, 0);
    $.Toybox.Test.assert(primaryComps.weatherCond == $.Toybox.Weather.CONDITION_CLEAR);
    return true;
}

//
// Verify refreshStepGoal retries same day after null or non-positive result, recalculates stepRatio on wake, and refreshes next day
//
(:test)
function testStepGoalRetry(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var comps = new TestableFaceComplications();
    comps.mockTodayKey = 200;
    comps.mockStepGoal = null;
    comps.stepGoalFetchCalls = 0;
    comps.setStepGoalForTest(null);

    // Initial null fetch should not latch _stepGoalDay
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.stepGoalFetchCalls, 1);
    comps.updateComplicationValue(comps.idSteps, 5000);

    // Non-positive goal (0) should also NOT latch _stepGoalDay
    comps.mockStepGoal = 0;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.stepGoalFetchCalls, 2);

    // Same-day wake retries, picks up valid goal, and immediately recalculates stepRatio
    comps.mockStepGoal = 20000;
    comps.needsBackgroundRedraw = false;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.stepGoalFetchCalls, 3);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.25);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    // Same-day wake after success uses cached goal without refetching
    comps.mockStepGoal = 5000;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.stepGoalFetchCalls, 3);

    // Next calendar day refreshes step goal and recalculates stepRatio immediately
    comps.mockTodayKey = 201;
    comps.needsBackgroundRedraw = false;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.stepGoalFetchCalls, 4);
    $.Toybox.Test.assertEqual(comps.stepRatio, 1.0);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);

    // Float-in-thousands steps (10.0 -> 10,000) recalculated across a goal change must not double-normalize
    comps.updateComplicationValue(comps.idSteps, 10.0);
    comps.mockTodayKey = 202;
    comps.mockStepGoal = 20000;
    comps.needsBackgroundRedraw = false;
    comps.refreshOnWake();
    $.Toybox.Test.assertEqual(comps.stepGoalFetchCalls, 5);
    $.Toybox.Test.assertEqual(comps.stepRatio, 0.5);
    $.Toybox.Test.assertEqual(comps.needsBackgroundRedraw, true);
    return true;
}

//
// Verify that EVERY color actually emitted by FaceView.renderStatic() exists in getRequiredPalette()
//
(:test)
function testPaletteCompleteness(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var palette = $.FaceLogic.getRequiredPalette();
    $.Toybox.Test.assert(palette.size() <= 4);

    var view = new $.FaceView();
    var mockDc = new MockDc();
    var ratios = [0.0, 0.5, 1.0] as $.Toybox.Lang.Array<$.Toybox.Lang.Float>;
    for (var r = 0; r < ratios.size(); r++) {
        view.data.stepRatio = ratios[r];
        view.renderStatic(mockDc as $.Toybox.Graphics.Dc);
    }

    $.Toybox.Test.assert(mockDc.setColorFg.size() > 0);
    for (var i = 0; i < mockDc.setColorFg.size(); i++) {
        $.Toybox.Test.assert(palette.indexOf(mockDc.setColorFg[i]) != -1);
        $.Toybox.Test.assert(palette.indexOf(mockDc.setColorBg[i]) != -1);
    }
    return true;
}

//
// Verify FaceRenderer primitives directly (geometry, colors, pen widths, justifications)
//
(:test)
function testFaceRenderer(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var mockDc = new MockDc();

    // 1. Test Ring Arc (50% clockwise from 12 o'clock lands at 270 deg)
    $.FaceRenderer.drawRingArc(
        mockDc as $.Toybox.Graphics.Dc,
        $.LayoutGenerated.RING_STEPS_R,
        0.5,
        $.FaceLogic.COLOR_CYAN
    );
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastX, $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(mockDc.lastY, $.LayoutGenerated.CY);
    $.Toybox.Test.assertEqual(mockDc.lastR, $.LayoutGenerated.RING_STEPS_R);
    $.Toybox.Test.assertEqual(mockDc.lastPenWidth, $.LayoutGenerated.RING_WIDTH);
    $.Toybox.Test.assertEqual(mockDc.lastFgColor, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(mockDc.lastBgColor, $.FaceLogic.COLOR_BLACK);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, $.LayoutGenerated.ARC_START);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 270);

    // 2. Test Heart Icon (exact lobe coordinates, colors, and polygon vertices)
    $.FaceRenderer.drawHeartIcon(mockDc as $.Toybox.Graphics.Dc, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillCircleX[0], $.LayoutGenerated.HEART_LOBE_L_X);
    $.Toybox.Test.assertEqual(mockDc.fillCircleX[1], $.LayoutGenerated.HEART_LOBE_R_X);
    $.Toybox.Test.assertEqual(mockDc.fillCircleY[0], $.LayoutGenerated.HEART_LOBE_Y);
    $.Toybox.Test.assertEqual(mockDc.fillCircleY[1], $.LayoutGenerated.HEART_LOBE_Y);
    $.Toybox.Test.assertEqual(mockDc.fillCircleR[0], $.LayoutGenerated.HEART_LOBE_R);
    $.Toybox.Test.assertEqual(mockDc.fillCircleR[1], $.LayoutGenerated.HEART_LOBE_R);
    $.Toybox.Test.assertEqual(mockDc.fillCircleFgColors[0], $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.fillCircleBgColors[0], $.FaceLogic.COLOR_BLACK);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonFgColors[0], $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonBgColors[0], $.FaceLogic.COLOR_BLACK);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonPts[0].size(), 3);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonPts[0][0][0], $.LayoutGenerated.HEART_POLY[0][0]);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonPts[0][2][1], $.LayoutGenerated.HEART_POLY[2][1]);

    // 3. Test Tight Text (characters, X/Y, justification, font, colors, and empty array)
    var charX = [100, 110, 120] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>;
    var chars = ["1", "2", "3"] as $.Toybox.Lang.Array<$.Toybox.Lang.String>;
    $.FaceRenderer.drawCachedTightText(mockDc as $.Toybox.Graphics.Dc, :mockFont as $.Toybox.Graphics.FontDefinition, chars, charX);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems.size(), 3);
    for (var i = 0; i < 3; i++) {
        $.Toybox.Test.assertEqual(mockDc.drawTextItems[i], chars[i]);
        $.Toybox.Test.assertEqual(mockDc.drawTextX[i], charX[i]);
        $.Toybox.Test.assertEqual(mockDc.drawTextY[i], $.LayoutGenerated.Y_TIME);
        $.Toybox.Test.assertEqual(mockDc.drawTextJustifications[i], $.Toybox.Graphics.TEXT_JUSTIFY_LEFT);
        $.Toybox.Test.assertEqual(mockDc.drawTextFonts[i], :mockFont);
        $.Toybox.Test.assertEqual(mockDc.drawTextFgColors[i], $.FaceLogic.COLOR_WHITE);
        $.Toybox.Test.assertEqual(mockDc.drawTextBgColors[i], $.Toybox.Graphics.COLOR_TRANSPARENT);
    }
    var emptyDc = new MockDc();
    $.FaceRenderer.drawCachedTightText(emptyDc as $.Toybox.Graphics.Dc, :mockFont as $.Toybox.Graphics.FontDefinition, [] as $.Toybox.Lang.Array<$.Toybox.Lang.String>, [] as $.Toybox.Lang.Array<$.Toybox.Lang.Number>);
    $.Toybox.Test.assertEqual(emptyDc.drawTextItems.size(), 0);

    // 4. Test Battery Icon (0% empty, 15% red fill = literal 2px, 100% full green fill)
    var emptyBattDc = new MockDc();
    $.FaceRenderer.drawBatteryIcon(emptyBattDc as $.Toybox.Graphics.Dc, 0, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectX[0], $.LayoutGenerated.BATT_NUB_X);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectY[0], $.LayoutGenerated.BATT_NUB_Y);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectW[0], $.LayoutGenerated.BATT_NUB_W);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectH[0], $.LayoutGenerated.BATT_NUB_H);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectFgColors[0], $.FaceLogic.COLOR_WHITE);
    $.Toybox.Test.assertEqual(emptyBattDc.fillRectBgColors[0], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(emptyBattDc.drawRectangleCalls, 1);
    $.Toybox.Test.assertEqual(emptyBattDc.drawRectPenWidths[0], $.LayoutGenerated.BATT_OUTLINE_W);
    $.Toybox.Test.assertEqual(emptyBattDc.drawRectFgColors[0], $.FaceLogic.COLOR_WHITE);
    $.Toybox.Test.assertEqual(emptyBattDc.drawRectBgColors[0], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(emptyBattDc.lastRectX, $.LayoutGenerated.BATT_BODY_X);
    $.Toybox.Test.assertEqual(emptyBattDc.lastRectY, $.LayoutGenerated.BATT_BODY_Y);
    $.Toybox.Test.assertEqual(emptyBattDc.lastRectW, $.LayoutGenerated.BATT_BODY_W);
    $.Toybox.Test.assertEqual(emptyBattDc.lastRectH, $.LayoutGenerated.BATT_BODY_H);

    var lowBattDc = new MockDc();
    $.FaceRenderer.drawBatteryIcon(lowBattDc as $.Toybox.Graphics.Dc, 2, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectangleCalls, 2);
    $.Toybox.Test.assertEqual(lowBattDc.drawRectangleCalls, 1);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectFgColors[0], $.FaceLogic.COLOR_WHITE);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectFgColors[1], $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectBgColors[1], $.Toybox.Graphics.COLOR_TRANSPARENT);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectX[1], $.LayoutGenerated.BATT_FILL_X);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectW[1], $.LayoutGenerated.BATT_FILL_W);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectH[1], 2);
    $.Toybox.Test.assertEqual(lowBattDc.fillRectY[1], $.LayoutGenerated.BATT_FILL_BOTTOM - 2);

    var fullBattDc = new MockDc();
    $.FaceRenderer.drawBatteryIcon(fullBattDc as $.Toybox.Graphics.Dc, $.LayoutGenerated.BATT_FILL_MAX_H, $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(fullBattDc.fillRectangleCalls, 2);
    $.Toybox.Test.assertEqual(fullBattDc.drawRectangleCalls, 1);
    $.Toybox.Test.assertEqual(fullBattDc.fillRectFgColors[1], $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(fullBattDc.fillRectX[1], $.LayoutGenerated.BATT_FILL_X);
    $.Toybox.Test.assertEqual(fullBattDc.fillRectW[1], $.LayoutGenerated.BATT_FILL_W);
    $.Toybox.Test.assertEqual(fullBattDc.fillRectH[1], $.LayoutGenerated.BATT_FILL_MAX_H);
    $.Toybox.Test.assertEqual(fullBattDc.fillRectY[1], $.LayoutGenerated.BATT_FILL_BOTTOM - $.LayoutGenerated.BATT_FILL_MAX_H);
    return true;
}

//
// Verify full static render pass at 0%, 50%, and 100% steps with exact clear rect, colors, and zero AA/clip
//
(:test)
function testAlwaysOnStaticUI(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();

    // 0% steps: clears full screen in black, draws red heart, zero arcs/circles
    var zeroDc = new MockDc();
    view.data.stepRatio = 0.0;
    view.renderStatic(zeroDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(zeroDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(zeroDc.fillRectX[0], 0);
    $.Toybox.Test.assertEqual(zeroDc.fillRectY[0], 0);
    $.Toybox.Test.assertEqual(zeroDc.fillRectW[0], $.LayoutGenerated.WIDTH);
    $.Toybox.Test.assertEqual(zeroDc.fillRectH[0], $.LayoutGenerated.HEIGHT);
    $.Toybox.Test.assertEqual(zeroDc.fillRectFgColors[0], $.FaceLogic.COLOR_BLACK);
    $.Toybox.Test.assertEqual(zeroDc.setAntiAliasCalls, 0);
    $.Toybox.Test.assertEqual(zeroDc.setClipCalls, 0);
    $.Toybox.Test.assertEqual(zeroDc.clearClipCalls, 0);
    $.Toybox.Test.assertEqual(zeroDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(zeroDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(zeroDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(zeroDc.fillCircleFgColors[0], $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(zeroDc.fillPolygonCalls, 1);
    $.Toybox.Test.assertEqual(zeroDc.fillPolygonFgColors[0], $.FaceLogic.COLOR_RED);

    // 50% steps: partial cyan arc from 90 to 270 deg
    var mockDc = new MockDc();
    view.data.stepRatio = 0.5;
    view.renderStatic(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(mockDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.setAntiAliasCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.setClipCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.clearClipCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(mockDc.lastR, $.LayoutGenerated.RING_STEPS_R);
    $.Toybox.Test.assertEqual(mockDc.lastPenWidth, $.LayoutGenerated.RING_WIDTH);
    $.Toybox.Test.assertEqual(mockDc.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(mockDc.lastStart, 90);
    $.Toybox.Test.assertEqual(mockDc.lastEnd, 270);
    $.Toybox.Test.assertEqual(mockDc.lastFgColor, $.FaceLogic.COLOR_RED); // heart drawn after ring
    $.Toybox.Test.assertEqual(mockDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.fillPolygonCalls, 1);

    // 100% steps: full cyan circle with no clipping
    var fullDc = new MockDc();
    view.data.stepRatio = 1.0;
    view.renderStatic(fullDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(fullDc.fillRectangleCalls, 1);
    $.Toybox.Test.assertEqual(fullDc.setAntiAliasCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.setClipCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.clearClipCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(fullDc.drawCircleCalls, 1);
    $.Toybox.Test.assertEqual(fullDc.lastR, $.LayoutGenerated.RING_STEPS_R);
    $.Toybox.Test.assertEqual(fullDc.lastPenWidth, $.LayoutGenerated.RING_WIDTH);
    $.Toybox.Test.assertEqual(fullDc.fillCircleCalls, 2);
    $.Toybox.Test.assertEqual(fullDc.fillPolygonCalls, 1);
    return true;
}

//
// Verify that ring arc clamping prevents out-of-bounds spans, NaN, and start == end 360-deg artifacts
//
(:test)
function testRingArcClamping(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    // Ratio > 1.0 draws full circle via drawCircle
    var dcOver = new MockDc();
    $.FaceRenderer.drawRingArc(dcOver as $.Toybox.Graphics.Dc, 100, 1.5, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(dcOver.drawCircleCalls, 1);
    $.Toybox.Test.assertEqual(dcOver.drawArcCalls, 0);

    // Ratio == 1.0 draws full circle via drawCircle with exact geometry and colors
    var dcFull = new MockDc();
    $.FaceRenderer.drawRingArc(dcFull as $.Toybox.Graphics.Dc, 100, 1.0, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(dcFull.drawCircleCalls, 1);
    $.Toybox.Test.assertEqual(dcFull.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(dcFull.lastX, $.LayoutGenerated.CX);
    $.Toybox.Test.assertEqual(dcFull.lastY, $.LayoutGenerated.CY);
    $.Toybox.Test.assertEqual(dcFull.lastR, 100);
    $.Toybox.Test.assertEqual(dcFull.lastPenWidth, $.LayoutGenerated.RING_WIDTH);
    $.Toybox.Test.assertEqual(dcFull.lastFgColor, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(dcFull.lastBgColor, $.FaceLogic.COLOR_BLACK);

    // Ratio 0.9999 sweeps 359 deg clockwise from 90 to 91 deg (no premature full-circle snap)
    var dc359 = new MockDc();
    $.FaceRenderer.drawRingArc(dc359 as $.Toybox.Graphics.Dc, 100, 0.9999, $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(dc359.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(dc359.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(dc359.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(dc359.lastStart, 90);
    $.Toybox.Test.assertEqual(dc359.lastEnd, 91);

    // Ratio 0.99 sweeps 356 deg clockwise from 90 to 94 deg
    var dc99 = new MockDc();
    $.FaceRenderer.drawRingArc(dc99 as $.Toybox.Graphics.Dc, 100, 0.99, $.FaceLogic.COLOR_GREEN);
    $.Toybox.Test.assertEqual(dc99.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(dc99.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(dc99.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(dc99.lastStart, 90);
    $.Toybox.Test.assertEqual(dc99.lastEnd, 94);

    // Quarter-turn ratios clockwise from 12 o'clock (90 deg)
    var dc75 = new MockDc();
    $.FaceRenderer.drawRingArc(dc75 as $.Toybox.Graphics.Dc, 100, 0.75, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(dc75.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(dc75.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(dc75.lastStart, 90);
    $.Toybox.Test.assertEqual(dc75.lastEnd, 180);

    var dc25 = new MockDc();
    $.FaceRenderer.drawRingArc(dc25 as $.Toybox.Graphics.Dc, 100, 0.25, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(dc25.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(dc25.lastDirection, $.Toybox.Graphics.ARC_CLOCKWISE);
    $.Toybox.Test.assertEqual(dc25.lastStart, 90);
    $.Toybox.Test.assertEqual(dc25.lastEnd, 0);

    // Exact 1-degree truncation boundary: 0.0027 -> 0 (skip), 0.0028 -> 1 deg
    var dcBelow = new MockDc();
    $.FaceRenderer.drawRingArc(dcBelow as $.Toybox.Graphics.Dc, 100, 0.0027, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(dcBelow.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(dcBelow.drawCircleCalls, 0);

    var dcOne = new MockDc();
    $.FaceRenderer.drawRingArc(dcOne as $.Toybox.Graphics.Dc, 100, 0.0028, $.FaceLogic.COLOR_CYAN);
    $.Toybox.Test.assertEqual(dcOne.drawArcCalls, 1);
    $.Toybox.Test.assertEqual(dcOne.drawCircleCalls, 0);
    $.Toybox.Test.assertEqual(dcOne.lastEnd, 89);
    $.Toybox.Test.assert(dcOne.lastEnd != dcOne.lastStart);

    // Ratio <= 0 or NaN does not draw
    var dcZero = new MockDc();
    $.FaceRenderer.drawRingArc(dcZero as $.Toybox.Graphics.Dc, 100, 0.0, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(dcZero.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(dcZero.drawCircleCalls, 0);

    var dcNeg = new MockDc();
    $.FaceRenderer.drawRingArc(dcNeg as $.Toybox.Graphics.Dc, 100, -0.5, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(dcNeg.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(dcNeg.drawCircleCalls, 0);

    var nanRatio = $.Toybox.Math.sqrt(-1.0).toFloat();
    var dcNan = new MockDc();
    $.FaceRenderer.drawRingArc(dcNan as $.Toybox.Graphics.Dc, 100, nanRatio, $.FaceLogic.COLOR_RED);
    $.Toybox.Test.assertEqual(dcNan.drawArcCalls, 0);
    $.Toybox.Test.assertEqual(dcNan.drawCircleCalls, 0);
    return true;
}

//
// Verify FaceDelegate touch hitbox routing (all 4 corners + edges) and onPress() handling
//
(:test)
function testDelegateHitboxes(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var view = new $.FaceView();
    var delegate = new $.FaceDelegate(view);

    // Inside HR hitbox (center + all 4 inclusive corners)
    var hrCenterX = ($.LayoutGenerated.TOUCH_HR_X1 + $.LayoutGenerated.TOUCH_HR_X2) / 2;
    var hrCenterY = ($.LayoutGenerated.TOUCH_HR_Y1 + $.LayoutGenerated.TOUCH_HR_Y2) / 2;
    var hrHit = delegate.getComplicationAt(hrCenterX, hrCenterY);
    $.Toybox.Test.assert(hrHit != null && hrHit.equals(view.data.idHR));
    hrHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X1, $.LayoutGenerated.TOUCH_HR_Y1);
    $.Toybox.Test.assert(hrHit != null && hrHit.equals(view.data.idHR));
    hrHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X2, $.LayoutGenerated.TOUCH_HR_Y1);
    $.Toybox.Test.assert(hrHit != null && hrHit.equals(view.data.idHR));
    hrHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X1, $.LayoutGenerated.TOUCH_HR_Y2);
    $.Toybox.Test.assert(hrHit != null && hrHit.equals(view.data.idHR));
    hrHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X2, $.LayoutGenerated.TOUCH_HR_Y2);
    $.Toybox.Test.assert(hrHit != null && hrHit.equals(view.data.idHR));

    // Just outside HR hitbox (left, top, bottom miss; right side borders battery hitbox)
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X1 - 1, hrCenterY) == null);
    var battAdjacent = delegate.getComplicationAt($.LayoutGenerated.TOUCH_HR_X2 + 1, hrCenterY);
    $.Toybox.Test.assert(battAdjacent != null && battAdjacent.equals(view.data.idBattery));
    $.Toybox.Test.assert(delegate.getComplicationAt(hrCenterX, $.LayoutGenerated.TOUCH_HR_Y1 - 1) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(hrCenterX, $.LayoutGenerated.TOUCH_HR_Y2 + 1) == null);

    // Inside Battery hitbox (center + all 4 inclusive corners)
    var battCenterX = ($.LayoutGenerated.TOUCH_BATT_X1 + $.LayoutGenerated.TOUCH_BATT_X2) / 2;
    var battCenterY = ($.LayoutGenerated.TOUCH_BATT_Y1 + $.LayoutGenerated.TOUCH_BATT_Y2) / 2;
    var battHit = delegate.getComplicationAt(battCenterX, battCenterY);
    $.Toybox.Test.assert(battHit != null && battHit.equals(view.data.idBattery));
    battHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_BATT_X1, $.LayoutGenerated.TOUCH_BATT_Y1);
    $.Toybox.Test.assert(battHit != null && battHit.equals(view.data.idBattery));
    battHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_BATT_X2, $.LayoutGenerated.TOUCH_BATT_Y1);
    $.Toybox.Test.assert(battHit != null && battHit.equals(view.data.idBattery));
    battHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_BATT_X1, $.LayoutGenerated.TOUCH_BATT_Y2);
    $.Toybox.Test.assert(battHit != null && battHit.equals(view.data.idBattery));
    battHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_BATT_X2, $.LayoutGenerated.TOUCH_BATT_Y2);
    $.Toybox.Test.assert(battHit != null && battHit.equals(view.data.idBattery));

    // Just outside Battery hitbox (1px left hits HR; right, top, bottom miss)
    var hrAdjacent = delegate.getComplicationAt($.LayoutGenerated.TOUCH_BATT_X1 - 1, battCenterY);
    $.Toybox.Test.assert(hrAdjacent != null && hrAdjacent.equals(view.data.idHR));
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_BATT_X2 + 1, battCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(battCenterX, $.LayoutGenerated.TOUCH_BATT_Y1 - 1) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(battCenterX, $.LayoutGenerated.TOUCH_BATT_Y2 + 1) == null);

    // Inside Temperature hitbox (center + all 4 inclusive corners)
    var tempCenterX = ($.LayoutGenerated.TOUCH_TEMP_X1 + $.LayoutGenerated.TOUCH_TEMP_X2) / 2;
    var tempCenterY = ($.LayoutGenerated.TOUCH_TEMP_Y1 + $.LayoutGenerated.TOUCH_TEMP_Y2) / 2;
    var tempHit = delegate.getComplicationAt(tempCenterX, tempCenterY);
    $.Toybox.Test.assert(tempHit != null && tempHit.equals(view.data.idWeatherTemp));
    tempHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_Y1);
    $.Toybox.Test.assert(tempHit != null && tempHit.equals(view.data.idWeatherTemp));
    tempHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X2, $.LayoutGenerated.TOUCH_TEMP_Y1);
    $.Toybox.Test.assert(tempHit != null && tempHit.equals(view.data.idWeatherTemp));
    tempHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X1, $.LayoutGenerated.TOUCH_TEMP_Y2);
    $.Toybox.Test.assert(tempHit != null && tempHit.equals(view.data.idWeatherTemp));
    tempHit = delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X2, $.LayoutGenerated.TOUCH_TEMP_Y2);
    $.Toybox.Test.assert(tempHit != null && tempHit.equals(view.data.idWeatherTemp));

    // Just outside Temperature hitbox (1px outside edges)
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X1 - 1, tempCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.TOUCH_TEMP_X2 + 1, tempCenterY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(tempCenterX, $.LayoutGenerated.TOUCH_TEMP_Y1 - 1) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt(tempCenterX, $.LayoutGenerated.TOUCH_TEMP_Y2 + 1) == null);

    // Outside all hitboxes (center of clock & bottom bezel)
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.CX, $.LayoutGenerated.CY) == null);
    $.Toybox.Test.assert(delegate.getComplicationAt($.LayoutGenerated.CX, $.LayoutGenerated.HEIGHT - 5) == null);

    // onPress() returns false on miss and executes cleanly on hits (exitTo may throw/return in simulator)
    var missEvt = new MockClickEvent($.LayoutGenerated.CX, $.LayoutGenerated.CY);
    $.Toybox.Test.assertEqual(delegate.onPress(missEvt as $.Toybox.WatchUi.ClickEvent), false);
    var hrEvt = new MockClickEvent(hrCenterX, hrCenterY);
    delegate.onPress(hrEvt as $.Toybox.WatchUi.ClickEvent);
    var battEvt = new MockClickEvent(battCenterX, battCenterY);
    delegate.onPress(battEvt as $.Toybox.WatchUi.ClickEvent);
    var tempEvt = new MockClickEvent(tempCenterX, tempCenterY);
    delegate.onPress(tempEvt as $.Toybox.WatchUi.ClickEvent);
    return true;
}

//
// Verify end-to-end lifecycle: getInitialView, cache hit/miss, DC setup, null-buffer fallback, onExitSleep, and onStop
//
(:test)
function testViewLifecycle(logger as $.Toybox.Test.Logger) as $.Toybox.Lang.Boolean {
    var app = new $.FaceApp();
    var initialView = app.getInitialView() as $.Toybox.Lang.Array<$.Toybox.Lang.Object>;
    $.Toybox.Test.assertEqual(initialView.size(), 2);
    $.Toybox.Test.assert(initialView[0] instanceof $.FaceView);
    $.Toybox.Test.assert(initialView[1] instanceof $.FaceDelegate);

    var view = new CountingFaceView();
    var mockDc = new MockDc();

    // 1. onLayout loads vector font and allocates the 2-bit static buffer
    view.onLayout(mockDc as $.Toybox.Graphics.Dc);
    var buf = view.initializeStaticBuffer();
    $.Toybox.Test.assert(buf != null);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, true);
    $.Toybox.Test.assertEqual(view.renderStaticCalls, 0);

    // 2. First onUpdate renders into the real paletted BufferedBitmap DC, clears flag, and blits at (0, 0)
    view.data.stepRatio = 0.50;
    view.data.updateComplicationValue(view.data.idWeatherTemp, 7);
    view.data.updateComplicationValue(view.data.idWeatherCond, $.Toybox.Weather.CONDITION_CLEAR);
    view.onUpdate(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(view.renderStaticCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.clearClipCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapX[0], 0);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapY[0], 0);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapAntiAlias[0], false);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates.size(), 3);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[0], false);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[1], true);
    $.Toybox.Test.assertEqual(mockDc.antiAliasStates[2], false);
    $.Toybox.Test.assertEqual(mockDc.drawTextItems.size(), 7);

    // 3. Second onUpdate MUST reuse cached buffer without calling renderStatic again
    view.onUpdate(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(view.renderStaticCalls, 1);
    $.Toybox.Test.assertEqual(mockDc.clearClipCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapCalls, 2);

    // 4. Dirty redraw at 100% steps ring calls renderStatic once more and exercises dc.drawCircle
    view.data.stepRatio = 1.0;
    view.data.needsBackgroundRedraw = true;
    view.onUpdate(mockDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.data.needsBackgroundRedraw, false);
    $.Toybox.Test.assertEqual(view.renderStaticCalls, 2);
    $.Toybox.Test.assertEqual(mockDc.clearClipCalls, 3);
    $.Toybox.Test.assertEqual(mockDc.drawBitmapCalls, 3);

    // 5. Null-buffer fallback draws static elements directly onto main DC with zero drawBitmap calls
    var fallbackDc = new MockDc();
    view.simulateNullBuffer = true;
    view.data.stepRatio = 0.5;
    view.data.updateBatteryPercent(50.0);
    view.onUpdate(fallbackDc as $.Toybox.Graphics.Dc);
    $.Toybox.Test.assertEqual(view.renderStaticCalls, 3);
    $.Toybox.Test.assertEqual(fallbackDc.drawBitmapCalls, 0);
    $.Toybox.Test.assertEqual(fallbackDc.fillRectangleCalls, 3); // bg clear + battery nub + battery fill
    $.Toybox.Test.assertEqual(fallbackDc.drawArcCalls, 1);

    // 6. Wake sync and clean shutdown
    view.onExitSleep();
    app.onStop(null);
    return true;
}
