import Toybox.Application;
import Toybox.WatchUi;

class FaceApp extends $.Toybox.Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    // Return the initial view of your application here
    function getInitialView() as [$.Toybox.WatchUi.Views] or [$.Toybox.WatchUi.Views, $.Toybox.WatchUi.InputDelegates] {
        var view = new FaceView();
        return [ view, new FaceDelegate(view) ];
    }

}
