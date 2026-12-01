import Toybox.Application;
import Toybox.Lang;
import Toybox.WatchUi;

// Application entry point. Creates the services once at start-up, restores
// any interrupted session, and saves state on exit.
class TasbeehApp extends Application.AppBase {
    private var _counting as CountingService? = null;
    private var _salah as SalahTasbeehService? = null;
    private var _settings as SettingsService? = null;
    private var _haptics as HapticManager? = null;
    private var _library as DhikrLibraryService? = null;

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
        var settings = new SettingsService(store);
        _settings = settings;
        _haptics = new HapticManager(settings);
        _library = new DhikrLibraryService(store, new PropertyReader());
    }

    function onStop(state as Dictionary?) as Void {
        var counting = _counting;
        if (counting != null) {
            counting.onAppStop();
        }
    }

    // Phone settings changed (custom Dhikr names and targets).
    function onSettingsChanged() as Void {
        var library = _library;
        if (library != null) {
            library.reload();
        }
        WatchUi.requestUpdate();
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

    function getSettings() as SettingsService {
        return _settings as SettingsService;
    }

    function getHaptics() as HapticManager {
        return _haptics as HapticManager;
    }

    function getLibrary() as DhikrLibraryService {
        return _library as DhikrLibraryService;
    }
}

function getApp() as TasbeehApp {
    return Application.getApp() as TasbeehApp;
}
