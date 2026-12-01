import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Application entry point. Creates the services once at start-up, restores
// any interrupted session, and saves state on exit.
class TasbeehApp extends Application.AppBase {
    private var _counting as CountingService? = null;

    function initialize() {
        AppBase.initialize();
    }

    function onStart(state as Dictionary?) as Void {
        Log.info("v" + Constants.APP_VERSION + " | " + DeviceCapabilities.describe());
        var clock = new Clock();
        var store = new StorageManager(new StorageBackend());
        if (!store.ensureSchema()) {
            Log.info("Storage schema check failed");
        }
        _counting = new CountingService(store, clock, SessionRecoveryService.recover(store, clock));
    }

    function onStop(state as Dictionary?) as Void {
        var counting = _counting;
        if (counting != null) {
            counting.onAppStop();
        }
    }

    function getInitialView() as [Views] or [Views, InputDelegates] {
        var view = new HomeView();
        return [view, new HomeDelegate(view)];
    }

    function getCountingService() as CountingService {
        return _counting as CountingService;
    }
}

function getApp() as TasbeehApp {
    return Application.getApp() as TasbeehApp;
}
