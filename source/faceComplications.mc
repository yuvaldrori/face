//
// faceComplications.mc
// Encapsulates Toybox Complications management and data state
//

import Toybox.ActivityMonitor;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class FaceComplications {

    // Data State
    public var batteryRatio as Float = 0.0;
    public var stepRatio as Float = 0.0;
    public var hrStr as String = FaceLogic.STR_DASHES;
    public var tempStr as String = FaceLogic.STR_TEMP_DASHES;

    // Internal tracking for static buffer refresh
    public var needsBackgroundRedraw as Boolean = true;

    // Complication IDs
    public var idSteps as Complications.Id;
    public var idBattery as Complications.Id;
    public var idHR as Complications.Id;
    public var idWeatherTemp as Complications.Id;
    private var _complicationIds as Array<Complications.Id>;

    function initialize() {
        Complications.registerComplicationChangeCallback(self.method(:onComplicationChanged));

        idSteps = new Complications.Id(Complications.COMPLICATION_TYPE_STEPS);
        idBattery = new Complications.Id(Complications.COMPLICATION_TYPE_BATTERY);
        idHR = new Complications.Id(Complications.COMPLICATION_TYPE_HEART_RATE);
        idWeatherTemp = new Complications.Id(Complications.COMPLICATION_TYPE_CURRENT_TEMPERATURE);
        _complicationIds = [idSteps, idBattery, idHR, idWeatherTemp];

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
    private function safeGetComplication(id as Complications.Id) as Complications.Complication? {
        try {
            return Complications.getComplication(id);
        } catch (e) {
            return null;
        }
    }

    //
    // Handle Complication Data Updates
    //
    function onComplicationChanged(id as Complications.Id) as Void {
        var complication = safeGetComplication(id);
        if (complication == null) { return; }

        if (updateComplicationValue(id, complication.value)) {
            WatchUi.requestUpdate();
        }
    }

    //
    // Update internal state from complication values; returns true if displayed state changed
    //
    public function updateComplicationValue(id as Complications.Id, val as Object?) as Boolean {
        var numVal = (val instanceof Number || val instanceof Float || val instanceof Long || val instanceof Double)
            ? (val as Numeric)
            : null;

        if (id.equals(idSteps)) {
            var info = ActivityMonitor.getInfo();
            var goal = (info != null) ? info.stepGoal : null;
            var steps = FaceLogic.normalizeComplicationSteps(numVal);
            var newRatio = FaceLogic.getStepRatio(steps, goal);
            if (newRatio != stepRatio) {
                stepRatio = newRatio;
                needsBackgroundRedraw = true;
                return true;
            }
        } else if (id.equals(idBattery)) {
            var newRatio = FaceLogic.getBatteryRatio(numVal);
            if (newRatio != batteryRatio) {
                batteryRatio = newRatio;
                needsBackgroundRedraw = true;
                return true;
            }
        } else if (id.equals(idHR)) {
            var newHrStr = FaceLogic.getHeartRateString((numVal != null) ? numVal.toNumber() : null);
            if (!newHrStr.equals(hrStr)) {
                hrStr = newHrStr;
                return true;
            }
        } else if (id.equals(idWeatherTemp)) {
            var newTempStr = FaceLogic.getTempString(numVal);
            if (!newTempStr.equals(tempStr)) {
                tempStr = newTempStr;
                return true;
            }
        }
        return false;
    }

    //
    // Query latest complication values on wake
    //
    public function refreshFromComplications() as Void {
        for (var i = 0; i < _complicationIds.size(); i++) {
            var id = _complicationIds[i];
            var complication = safeGetComplication(id);
            if (complication != null) {
                updateComplicationValue(id, complication.value);
            }
        }
    }

}
