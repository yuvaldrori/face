//
// faceDelegate.mc
// Input delegate for handling touch complications on Fenix 8
//

import Toybox.WatchUi;
import Toybox.Complications;
import Toybox.Graphics;

class FaceDelegate extends $.Toybox.WatchUi.WatchFaceDelegate {

    private var _view as FaceView;

    function initialize(view as FaceView) {
        WatchFaceDelegate.initialize();
        _view = view;
    }

    //
    // Handle tap events to launch complication widgets
    //
    function onPress(evt as $.Toybox.WatchUi.ClickEvent) as $.Toybox.Lang.Boolean {
        var coords = evt.getCoordinates();
        var x = coords[0];
        var y = coords[1];
        
        // 1. Heart Rate Area Check
        if (y >= $.LayoutGenerated.TOUCH_HR_Y1 && y <= $.LayoutGenerated.TOUCH_HR_Y2 &&
            x >= $.LayoutGenerated.TOUCH_HR_X1 && x <= $.LayoutGenerated.TOUCH_HR_X2) {
            var id = _view._data._idHR;
            if (id != null) {
                Complications.exitTo(id as Complications.Id);
                return true;
            }
        }

        // 2. Temperature Area Check
        if (y >= $.LayoutGenerated.TOUCH_TEMP_Y1 && y <= $.LayoutGenerated.TOUCH_TEMP_Y2 &&
            x >= $.LayoutGenerated.TOUCH_TEMP_X1 && x <= $.LayoutGenerated.TOUCH_TEMP_X2) {
            var id = _view._data._idWeatherTemp;
            if (id != null) {
                Complications.exitTo(id as Complications.Id);
                return true;
            }
        }

        return false;
    }
}
