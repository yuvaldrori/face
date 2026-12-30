//
// faceComplications.mc
// Encapsulates Toybox Complications management and data state
//

import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.Time;
import Toybox.Weather;

class FaceComplications {

    private const _WEATHER_FALLBACK_INTERVAL_MS = 900000; // 15 minutes

    // Data State
    public var batteryRatio as Float = 0.0;
    public var batteryFillH as Number = 0;
    public var batteryColor as Graphics.ColorValue = FaceLogic.COLOR_RED;
    public var stepRatio as Float = 0.0;
    public var hrStr as String = FaceLogic.STR_DASHES;
    public var battStr as String = FaceLogic.STR_BATT_DASHES;
    public var tempPart as String = FaceLogic.STR_TEMP_DASHES;
    public var weatherCond as Number? = null;
    public var weatherLine1 as String = FaceLogic.STR_TEMP_DASHES;
    public var weatherLine2 as String = "";

    // Dirty flags for reactive rendering
    public var needsBackgroundRedraw as Boolean = true;

    // Complication IDs
    public var idSteps as Complications.Id;
    public var idBattery as Complications.Id;
    public var idHR as Complications.Id;
    public var idWeatherTemp as Complications.Id;
    public var idWeatherCond as Complications.Id;
    private var _complicationIds as Array<Complications.Id>;
    private var _stepGoal as Number? = null;
    private var _stepGoalDay as Number = -1;
    private var _lastSteps as Numeric? = null;
    private var _lastHr as Number? = null;
    private var _usingWeatherFallback as Boolean = false;
    private var _lastWeatherFallbackMs as Number? = null;

    function initialize() {
        Complications.registerComplicationChangeCallback(self.method(:onComplicationChanged));

        idSteps = new Complications.Id(Complications.COMPLICATION_TYPE_STEPS);
        idBattery = new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY);
        idHR = new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE);
        idWeatherTemp = new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE);
        idWeatherCond = new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_WEATHER);
        _complicationIds = [idSteps, idBattery, idHR, idWeatherTemp, idWeatherCond];

        // Subscribe once at startup and keep active across sleep/wake (matches Garmin SDK sample)
        for (var i = 0; i < _complicationIds.size(); i++) {
            try {
                Complications.subscribeToUpdates(_complicationIds[i]);
            } catch (e) {}
        }
        refreshFromComplications();
    }

    //
    // Safely retrieve a complication without throwing on unavailable providers
    //
    protected function safeGetComplication(id as Complications.Id) as Complications.Complication? {
        try {
            return Complications.getComplication(id);
        } catch (e) {
            return null;
        }
    }

    //
    // Protected seam for monotonic millisecond timer (overridable in unit tests)
    //
    protected function getTimerMs() as Number {
        return System.getTimer();
    }

    //
    // Protected seam for Weather.getCurrentConditions() fallback (overridable in unit tests)
    //
    protected function fetchFallbackWeatherCondition() as Object? {
        try {
            var current = Weather.getCurrentConditions();
            return (current != null) ? current.condition : null;
        } catch (e) {
            return null;
        }
    }

    //
    // Protected seam for current calendar day key (overridable in unit tests)
    //
    protected function getTodayKey() as Number {
        return Time.today().value();
    }

    //
    // Protected seam for ActivityMonitor daily step goal (overridable in unit tests)
    //
    protected function fetchStepGoal() as Number? {
        var info = ActivityMonitor.getInfo();
        return (info != null) ? info.stepGoal : null;
    }

    //
    // Coerce arbitrary complication values to Numeric when compatible
    //
    private function toNumeric(val as Object?) as Numeric? {
        return (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double)
            ? (val as Numeric)
            : null;
    }

    //
    // Convert a Numeric to a Number, rejecting NaN and +/-Infinity on Float/Double values
    //
    private function toFiniteNumber(val as Numeric?) as Number? {
        if (val == null) { return null; }
        if (val instanceof Float || val instanceof Double) {
            if (!FaceLogic.isFiniteFloat(val.toFloat())) {
                return null;
            }
        }
        return val.toNumber();
    }

    //
    // Handle Complication Data Updates
    // Updates cached state only; the OS drives 1 Hz redraws when awake and 1/min when asleep
    //
    function onComplicationChanged(id as Complications.Id) as Void {
        if (id.equals(idBattery)) {
            refreshBatteryStats();
            return;
        }
        var complication = safeGetComplication(id);
        if (complication == null) { return; }

        updateComplicationValue(id, complication.value);
    }

    //
    // Update clamped battery percentage ratio [0.0, 1.0] and precompute glyph fill/color
    //
    public function updateBatteryPercent(percent as Object?) as Boolean {
        var newRatio = FaceLogic.getBatteryRatio(toNumeric(percent));
        if (newRatio != batteryRatio) {
            batteryRatio = newRatio;
            batteryFillH = FaceLogic.getBatteryFillHeight(newRatio);
            batteryColor = FaceLogic.getBatteryColor(newRatio);
            return true;
        }
        return false;
    }

    //
    // Update formatted battery-days display string from a numeric days value
    //
    public function updateBatteryDays(days as Object?) as Boolean {
        var newBattStr = FaceLogic.getBatteryDaysString(toNumeric(days));
        if (!newBattStr.equals(battStr)) {
            battStr = newBattStr;
            return true;
        }
        return false;
    }

    //
    // Read both battery percentage and estimated days from System.getSystemStats()
    //
    public function refreshBatteryStats() as Boolean {
        var stats = System.getSystemStats();
        var pctChanged = updateBatteryPercent(stats.battery);
        var daysChanged = updateBatteryDays(stats.batteryInDays);
        return pctChanged || daysChanged;
    }

    //
    // Refresh daily step goal at most once per calendar day (retries after null or non-positive goal)
    //
    private function refreshStepGoal() as Void {
        var today = getTodayKey();
        if (_stepGoalDay != today) {
            var goal = fetchStepGoal();
            if (goal != null && goal > 0) {
                var changed = (_stepGoal == null || _stepGoal != goal);
                _stepGoal = goal;
                _stepGoalDay = today;
                if (changed && _lastSteps != null) {
                    applySteps(_lastSteps);
                }
            }
        }
    }

    //
    // Apply normalized step count against the active step goal
    //
    private function applySteps(steps as Numeric?) as Boolean {
        _lastSteps = steps;
        var newRatio = FaceLogic.getStepRatio(steps, _stepGoal);
        if (FaceLogic.getArcSweepDegrees(newRatio) != FaceLogic.getArcSweepDegrees(stepRatio)) {
            stepRatio = newRatio;
            needsBackgroundRedraw = true;
            return true;
        }
        return false;
    }

    //
    // Validate and narrow a numeric weather value to a displayable CONDITION_* code
    //
    private function parseWeatherCondition(numVal as Numeric?) as Number? {
        var code = toFiniteNumber(numVal);
        return FaceLogic.isValidWeatherCondition(code) ? code : null;
    }

    //
    // Apply a pre-validated weather condition code to cached state without altering fallback mode
    //
    private function applyWeatherCondition(code as Number?) as Boolean {
        if (code == weatherCond) {
            return false;
        }
        weatherCond = code;
        weatherLine1 = FaceLogic.getWeatherLine1(tempPart, weatherCond);
        weatherLine2 = FaceLogic.getWeatherLine2(weatherCond);
        return true;
    }

    //
    // Throttled Weather.getCurrentConditions() fallback when COMPLICATION_TYPE_CURRENT_WEATHER is unavailable
    //
    private function refreshWeatherFallback(force as Boolean) as Void {
        var now = getTimerMs();
        var lastMs = _lastWeatherFallbackMs;
        if (!force && lastMs != null) {
            var elapsed = now - lastMs;
            if (elapsed >= 0 && elapsed < _WEATHER_FALLBACK_INTERVAL_MS) {
                return;
            }
        }
        _lastWeatherFallbackMs = now;

        var condVal = fetchFallbackWeatherCondition();
        applyWeatherCondition(parseWeatherCondition(toNumeric(condVal)));
    }

    //
    // Debug/test-only helper to inject a deterministic step goal (stripped from release builds)
    //
    (:debug)
    public function setStepGoalForTest(goal as Number?) as Void {
        _stepGoal = goal;
    }

    //
    // Update internal state from complication values; returns true if displayed state changed
    //
    public function updateComplicationValue(id as Complications.Id, val as Object?) as Boolean {
        var numVal = toNumeric(val);

        if (id.equals(idHR)) {
            var validRate = toFiniteNumber(numVal);
            if (validRate != null && (validRate <= 0 || validRate >= FaceLogic.HR_INVALID_SAMPLE)) {
                validRate = null;
            }
            if ((validRate == null && _lastHr == null) ||
                (validRate != null && _lastHr != null && validRate == _lastHr)) {
                return false;
            }
            _lastHr = validRate;
            hrStr = FaceLogic.getHeartRateString(validRate);
            return true;
        } else if (id.equals(idSteps)) {
            return applySteps(FaceLogic.normalizeComplicationSteps(numVal));
        } else if (id.equals(idWeatherTemp)) {
            var newTempPart = FaceLogic.getTempString(numVal);
            if (!newTempPart.equals(tempPart)) {
                tempPart = newTempPart;
                weatherLine1 = FaceLogic.getWeatherLine1(tempPart, weatherCond);
                return true;
            }
        } else if (id.equals(idWeatherCond)) {
            var code = parseWeatherCondition(numVal);
            if (code != null) {
                _usingWeatherFallback = false;
                return applyWeatherCondition(code);
            }
            if (_usingWeatherFallback) {
                return false;
            }
            return applyWeatherCondition(null);
        }
        return false;
    }

    //
    // Query latest complication values, daily step goal, and battery stats on startup
    //
    public function refreshFromComplications() as Void {
        refreshStepGoal();
        refreshBatteryStats();

        var gotWeatherCond = false;
        for (var i = 0; i < _complicationIds.size(); i++) {
            var id = _complicationIds[i];
            if (id.equals(idBattery)) { continue; }
            var complication = safeGetComplication(id);
            if (complication != null) {
                updateComplicationValue(id, complication.value);
                if (id.equals(idWeatherCond) && parseWeatherCondition(toNumeric(complication.value)) != null) {
                    gotWeatherCond = true;
                }
            }
        }

        _usingWeatherFallback = !gotWeatherCond;
        if (!gotWeatherCond) {
            refreshWeatherFallback(true);
        }
    }

    //
    // Lightweight wake sync: avoids re-polling already-subscribed complications on every wrist raise
    //
    public function refreshOnWake() as Void {
        refreshStepGoal();
        refreshBatteryStats();
        if (_usingWeatherFallback) {
            refreshWeatherFallback(false);
        }
    }

}
