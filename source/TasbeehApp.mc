import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Application entry point. Creates the services once at start-up, restores
// any interrupted session, and saves state on exit.
class TasbeehApp extends Application.AppBase {
    private var _counting as CountingService? = null;
    private var _salah as SalahTasbeehService? = null;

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
        var counting = new CountingService(store, clock, SessionRecoveryService.recover(store, clock));
        _counting = counting;
        _salah = new SalahTasbeehService(counting);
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

    function getSalahService() as SalahTasbeehService {
        return _salah as SalahTasbeehService;
    }
}

function getApp() as TasbeehApp {
    return Application.getApp() as TasbeehApp;
}
