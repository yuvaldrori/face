import Toybox.Application;
import Toybox.Complications;
import Toybox.Lang;
import Toybox.WatchUi;

class FaceApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStop(state as Dictionary?) as Void {
        Complications.registerComplicationChangeCallback(null);
        Complications.unsubscribeFromAllUpdates();
    }

    function getInitialView() as [WatchUi.Views] or [WatchUi.Views, WatchUi.InputDelegates] {
        var view = new FaceView();
        return [ view, new FaceDelegate(view) ];
    }

}
