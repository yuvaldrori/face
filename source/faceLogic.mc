//
// faceLogic.mc
// Stateless business logic and formatting helpers
//

import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

module FaceLogic {

    // Hardware-verified Palette Constants (Saturated for MIP)
    const COLOR_BLACK = Graphics.COLOR_BLACK as Graphics.ColorValue;
    const COLOR_DK_GRAY = Graphics.COLOR_DK_GRAY as Graphics.ColorValue;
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
    const STR_TEMP_DASHES = "--°";
    const DIGIT_STRINGS = ["0", "1", "2", "3", "4", "5", "6", "7", "8", "9"] as Array<String>;

    //
    // Format Celsius temperature as a rounded string
    //
    function getTempString(temp as Numeric?) as String {
        return (temp != null ? Math.round(temp.toFloat()).toNumber().toString() + "°" : STR_TEMP_DASHES);
    }

    //
    // Get the 2-bit (4-color) palette required for the static background buffer
    //
    function getRequiredPalette() as Array<Graphics.ColorValue> {
        return [
            COLOR_BLACK,
            COLOR_RED,
            COLOR_GREEN,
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
        return (ratio > 1.0) ? 1.0 : ((ratio < 0.0) ? 0.0 : ratio);
    }

    //
    // Normalize Garmin COMPLICATION_TYPE_STEPS values:
    // Garmin returns a Number below 10,000 steps and switches to a Float in thousands
    // (e.g. 10.0 for 10,000 steps) at >= 10,000 steps.
    //
    function normalizeComplicationSteps(steps as Numeric?) as Numeric? {
        if (steps instanceof Float) {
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
    // Get color for battery ring based on clamped ratio [0.0, 1.0]
    //
    function getBatteryColor(ratio as Float) as Graphics.ColorValue {
        return (ratio <= BATT_THRESHOLD_LOW) ? COLOR_RED : COLOR_GREEN;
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
