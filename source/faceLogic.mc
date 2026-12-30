//
// faceLogic.mc
// Stateless business logic and formatting helpers
//

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.Weather;

module FaceLogic {

    // Hardware-verified Palette Constants (Saturated for MIP)
    const COLOR_BLACK = Graphics.COLOR_BLACK as Graphics.ColorValue;
    const COLOR_WHITE = Graphics.COLOR_WHITE as Graphics.ColorValue;
    const COLOR_RED = 0xAA0000 as Graphics.ColorValue;    // Primary Red
    const COLOR_GREEN = 0x00AA00 as Graphics.ColorValue;  // Primary Green
    const COLOR_CYAN = 0x00AAFF as Graphics.ColorValue;   // Vivid Blue/Teal

    // Constants for business logic
    const PERCENT_MAX = 100.0;
    const DEFAULT_STEP_GOAL = 10000.0;
    const STEPS_FLOAT_SCALE = 1000.0;
    const BATT_THRESHOLD_LOW = 0.20;
    const HR_INVALID_SAMPLE = 255;

    const STR_DASHES = "--";
    const STR_BATT_DASHES = "--d";
    const STR_TEMP_DASHES = "--°";
    const DIGIT_STRINGS = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"] as Array<String>;

    //
    // Return true if a Float is finite (rejects NaN, +Infinity, and -Infinity)
    //
    function isFiniteFloat(f as Float) as Boolean {
        return (f - f) == 0.0;
    }

    //
    // Format Celsius temperature as a rounded string
    //
    function getTempString(temp as Numeric?) as String {
        if (temp == null) { return STR_TEMP_DASHES; }
        var f = temp.toFloat();
        if (!isFiniteFloat(f)) { return STR_TEMP_DASHES; }
        return Math.round(f).toNumber().toString() + "°";
    }

    //
    // Return true if a Toybox.Weather.CONDITION_* code has a displayable entry
    //
    function isValidWeatherCondition(condition as Number?) as Boolean {
        return condition != null &&
            condition != Weather.CONDITION_UNKNOWN &&
            condition >= 0 &&
            condition < WeatherGenerated.CONDITION_LINE1.size();
    }

    //
    // Build weather Line 1 from formatted temperature and pre-split condition prefix
    //
    function getWeatherLine1(tempPart as String, condition as Number?) as String {
        if (condition == null || !isValidWeatherCondition(condition)) { return tempPart; }
        var suffix = WeatherGenerated.CONDITION_LINE1[condition];
        return (suffix.length() > 0) ? (tempPart + " " + suffix) : tempPart;
    }

    //
    // Return pre-split weather Line 2 (or "" for single-line / unknown conditions)
    //
    function getWeatherLine2(condition as Number?) as String {
        if (condition == null || !isValidWeatherCondition(condition)) { return ""; }
        return WeatherGenerated.CONDITION_LINE2[condition];
    }

    //
    // Get the 2-bit palette required for the static background buffer
    //
    function getRequiredPalette() as Array<Graphics.ColorValue> {
        return [
            COLOR_BLACK,
            COLOR_RED,
            COLOR_CYAN
        ] as Array<Graphics.ColorValue>;
    }

    //
    // Format heart rate as a string, treating null, non-positive, or invalid (255) sentinels as dashes
    //
    function getHeartRateString(rate as Number?) as String {
        return (rate != null && rate > 0 && rate < HR_INVALID_SAMPLE) ? rate.toString() : STR_DASHES;
    }

    //
    // Calculate clamped ratio [0.0, 1.0] against a target maximum
    //
    function getClampedRatio(val as Numeric?, maxVal as Numeric?, defaultMax as Float) as Float {
        if (val == null) { return 0.0; }
        var activeMax = (maxVal != null && maxVal > 0) ? maxVal.toFloat() : defaultMax;
        var ratio = val.toFloat() / activeMax;
        if (!(ratio > 0.0)) { return 0.0; }
        return (ratio > 1.0) ? 1.0 : ratio;
    }

    //
    // Normalize Garmin COMPLICATION_TYPE_STEPS values:
    // Garmin returns a Number below 10,000 steps and switches to a Float in thousands
    // (e.g. 10.0 for 10,000 steps) at >= 10,000 steps.
    //
    function normalizeComplicationSteps(steps as Numeric?) as Numeric? {
        if (steps instanceof Float || steps instanceof Double) {
            return steps * STEPS_FLOAT_SCALE;
        }
        return steps;
    }

    //
    // Calculate clamped step ratio [0.0, 1.0] against a target goal (defaults to 10000.0)
    //
    function getStepRatio(steps as Numeric?, goal as Numeric?) as Float {
        return getClampedRatio(steps, goal, DEFAULT_STEP_GOAL);
    }

    //
    // Calculate clamped battery ratio [0.0, 1.0] from percentage [0, 100]
    //
    function getBatteryRatio(percent as Numeric?) as Float {
        return getClampedRatio(percent, PERCENT_MAX, PERCENT_MAX);
    }

    //
    // Get color for battery glyph fill (red strictly under 20%, green otherwise)
    //
    function getBatteryColor(ratio as Float) as Graphics.ColorValue {
        return (ratio != ratio || ratio < BATT_THRESHOLD_LOW) ? COLOR_RED : COLOR_GREEN;
    }

    //
    // Calculate vertical fill height [0, LayoutGenerated.BATT_FILL_MAX_H] for the battery glyph
    //
    function getBatteryFillHeight(ratio as Float) as Number {
        if (!(ratio > 0.0)) { return 0; }
        if (ratio >= 1.0) { return LayoutGenerated.BATT_FILL_MAX_H; }
        var h = Math.round(ratio * LayoutGenerated.BATT_FILL_MAX_H).toNumber();
        if (h < 1) { return 1; }
        return (h > LayoutGenerated.BATT_FILL_MAX_H) ? LayoutGenerated.BATT_FILL_MAX_H : h;
    }

    //
    // Format remaining battery life in days as a rounded integer string (e.g. "3d", "5d")
    //
    function getBatteryDaysString(days as Numeric?) as String {
        if (days == null) { return STR_BATT_DASHES; }
        var f = days.toFloat();
        if (!isFiniteFloat(f) || f < 0.0) { return STR_BATT_DASHES; }
        return Math.round(f).toNumber().toString() + "d";
    }

    //
    // Quantize a ratio into integer arc sweep degrees [0, LayoutGenerated.ARC_SPAN]
    //
    function getArcSweepDegrees(ratio as Float) as Number {
        if (!(ratio > 0.0)) { return 0; }
        return (ratio >= 1.0)
            ? LayoutGenerated.ARC_SPAN
            : (LayoutGenerated.ARC_SPAN * ratio).toNumber();
    }

}
