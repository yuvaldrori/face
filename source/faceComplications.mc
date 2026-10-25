//
// FaceComplications.mc
// Encapsulates Toybox Complications management and data state
//

import Toybox.Complications;
import Toybox.Lang;
import Toybox.ActivityMonitor;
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
    public var idSteps as Complications.Id? = null;
    public var idBattery as Complications.Id? = null;
    public var idHR as Complications.Id? = null;
    public var idWeatherTemp as Complications.Id? = null;
    private var _complicationIds as Array<Complications.Id?> = [] as Array<Complications.Id?>;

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
    // Handle Complication Data Updates
    //
    function onComplicationChanged(id as Complications.Id) as Void {
        var complication = Complications.getComplication(id) as $.Toybox.Complications.Complication?;
        if (complication == null || complication.value == null) { return; }

        updateComplicationValue(id, complication.value as $.Toybox.Lang.Object);
        $.Toybox.WatchUi.requestUpdate();
    }

    //
    // Update internal state from complication values
    //
    public function updateComplicationValue(id as Complications.Id, val as $.Toybox.Lang.Object) as Void {
        if (id.equals(idSteps)) {
            var info = $.Toybox.ActivityMonitor.getInfo();
            var goal = (info != null) ? info.stepGoal : null;
            var newRatio = $.FaceLogic.getStepRatio(val as $.Toybox.Lang.Numeric, goal);
            if (newRatio != stepRatio) {
                stepRatio = newRatio;
                needsBackgroundRedraw = true;
            }
        } else if (id.equals(idBattery)) {
            var newRatio = $.FaceLogic.getStepRatio(val as $.Toybox.Lang.Numeric, $.FaceLogic.PERCENT_MAX);
            if (newRatio != batteryRatio) {
                batteryRatio = newRatio;
                needsBackgroundRedraw = true;
            }
        } else if (id.equals(idHR)) {
            var hr = val as $.Toybox.Lang.Number;
            hrStr = $.FaceLogic.getHeartRateString(hr == -1 ? null : hr);
        } else if (id.equals(idWeatherTemp)) {
            tempStr = $.FaceLogic.getTempString(val as $.Toybox.Lang.Numeric);
        }
    }

    //
    // Query latest complication values on wake
    //
    public function refreshFromComplications() as Void {
        for (var i = 0; i < _complicationIds.size(); i++) {
            var id = _complicationIds[i];
            if (id != null) {
                var complication = Complications.getComplication(id) as $.Toybox.Complications.Complication?;
                if (complication != null && complication.value != null) {
                    updateComplicationValue(id, complication.value as $.Toybox.Lang.Object);
                }
            }
        }
    }

}
