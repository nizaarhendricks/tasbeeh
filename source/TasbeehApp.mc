import Toybox.Application;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Application entry point. Owns no business logic: it only creates the
// initial view. Services (counting, storage, haptics) are added from Phase 2.
class TasbeehApp extends Application.AppBase {

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        logStartup();
    }

    function onStop(state as Dictionary?) as Void {
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new HomeView();
        return [view, new HomeDelegate(view)];
    }

    // Debug builds print a device summary to the simulator console so each
    // test run records what the app detected. Release builds compile the
    // empty variant below instead.
    (:debug)
    private function logStartup() as Void {
        System.println("[Tasbeeh] v" + Constants.APP_VERSION + " | " + DeviceCapabilities.describe());
    }

    (:release)
    private function logStartup() as Void {
    }
}
