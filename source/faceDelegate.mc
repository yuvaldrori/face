//
// faceDelegate.mc
// Input delegate for handling touch complications on Fenix 8
//

import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class FaceDelegate extends WatchUi.WatchFaceDelegate {

    private var _view as FaceView;

    function initialize(view as FaceView) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    //
    // Resolve which complication (if any) lies at the given screen coordinates
    //
    public function getComplicationAt(x as Number, y as Number) as Complications.Id? {
        if (y >= LayoutGenerated.TOUCH_HR_Y1 && y <= LayoutGenerated.TOUCH_HR_Y2 &&
            x >= LayoutGenerated.TOUCH_HR_X1 && x <= LayoutGenerated.TOUCH_HR_X2) {
            return _view.data.idHR;
        }

        if (y >= LayoutGenerated.TOUCH_BATT_Y1 && y <= LayoutGenerated.TOUCH_BATT_Y2 &&
            x >= LayoutGenerated.TOUCH_BATT_X1 && x <= LayoutGenerated.TOUCH_BATT_X2) {
            return _view.data.idBattery;
        }

        if (y >= LayoutGenerated.TOUCH_TEMP_Y1 && y <= LayoutGenerated.TOUCH_TEMP_Y2 &&
            x >= LayoutGenerated.TOUCH_TEMP_X1 && x <= LayoutGenerated.TOUCH_TEMP_X2) {
            return _view.data.idWeatherTemp;
        }

        return null;
    }

    //
    // Handle press-and-hold events to launch complication widgets
    //
    function onPress(evt as WatchUi.ClickEvent) as Boolean {
        var coords = evt.getCoordinates();
        var id = getComplicationAt(coords[0], coords[1]);
        if (id == null) {
            return false;
        }

        try {
            Complications.exitTo(id);
            return true;
        } catch (e) {
            return false;
        }
    }
}
