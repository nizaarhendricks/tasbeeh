import Toybox.Lang;

// Test-only helpers. They are deliberately NOT annotated (:test), because the
// test runner executes every (:test) function as a test. The whole tests/
// folder is excluded from the release build in Phase 10 (release.jungle).

// In-memory storage. Values are deep-copied on write, like real storage,
// so later changes to an object cannot leak into what was "saved".
class MemoryStorageBackend extends StorageBackend {
    var data as Dictionary = {};
    var failWrites as Boolean = false;
    var writeCount as Number = 0;

    function initialize() {
        StorageBackend.initialize();
    }

    function getValue(key as String) {
        return data.hasKey(key) ? copyValue(data[key]) : null;
    }

    function setValue(key as String, value) as Boolean {
        if (failWrites) {
            return false;
        }
        data[key] = copyValue(value);
        writeCount += 1;
        return true;
    }

    function deleteValue(key as String) as Boolean {
        if (failWrites) {
            return false;
        }
        data.remove(key);
        return true;
    }

    function copyValue(value) {
        if (value instanceof Array) {
            var source = value as Array;
            var copy = [];
            for (var i = 0; i < source.size(); i++) {
                copy.add(copyValue(source[i]));
            }
            return copy;
        }
        if (value instanceof Dictionary) {
            var source = value as Dictionary;
            var copy = {};
            var keys = source.keys();
            for (var i = 0; i < keys.size(); i++) {
                copy[keys[i]] = copyValue(source[keys[i]]);
            }
            return copy;
        }
        return value;
    }
}

// A clock the test controls directly.
class TestClock extends Clock {
    var now as Number = 1796000000;
    var dateKey as Number = 20261201;

    function initialize() {
        Clock.initialize();
    }

    function nowSeconds() as Number {
        return now;
    }

    function dateKeyFor(seconds as Number) as Number {
        return dateKey;
    }

    function monthKeyFor(seconds as Number) as Number {
        return dateKey / 100;
    }

    function advance(seconds as Number) as Void {
        now += seconds;
    }
}

// A counter session with in-memory storage, as the app would create it.
class CountingFixture {
    var backend as MemoryStorageBackend;
    var clock as TestClock;
    var store as StorageManager;
    var service as CountingService;

    function initialize() {
        backend = new MemoryStorageBackend();
        clock = new TestClock();
        store = new StorageManager(backend);
        service = new CountingService(store, clock, null);
        service.startOrResumeQuick();
        service.onViewShown();
    }

    function incrementTimes(times as Number) as Number {
        var result = CountResult.OK;
        for (var i = 0; i < times; i++) {
            result = service.increment();
        }
        return result;
    }

    // Simulates the app being closed (or crashing) and opened again:
    // a fresh StorageManager and CountingService over the same stored data.
    function reopen() as CountingService {
        store = new StorageManager(backend);
        service = new CountingService(store, clock, SessionRecoveryService.recover(store, clock));
        return service;
    }

    function storedActive() as Dictionary? {
        var raw = backend.data["active"];
        return (raw instanceof Dictionary) ? raw as Dictionary : null;
    }

    function completed() as Array<Dictionary> {
        return store.loadCompleted(clock.dateKey / 100);
    }
}

// A Salah Tasbeeh session with in-memory storage.
class SalahFixture {
    var backend as MemoryStorageBackend;
    var clock as TestClock;
    var store as StorageManager;
    var counting as CountingService;
    var salah as SalahTasbeehService;

    function initialize() {
        backend = new MemoryStorageBackend();
        clock = new TestClock();
        store = new StorageManager(backend);
        counting = new CountingService(store, clock, null);
        salah = new SalahTasbeehService(counting);
        salah.start();
        counting.onViewShown();
    }

    // Returns the result of the last press.
    function press(times as Number) as Number {
        var result = CountResult.OK;
        for (var i = 0; i < times; i++) {
            result = salah.increment();
        }
        return result;
    }

    function reopen() as Void {
        store = new StorageManager(backend);
        counting = new CountingService(store, clock, SessionRecoveryService.recover(store, clock));
        salah = new SalahTasbeehService(counting);
    }

    function completed() as Array<Dictionary> {
        return store.loadCompleted(clock.dateKey / 100);
    }

    function session() as DhikrSession {
        return counting.getSession() as DhikrSession;
    }
}

// HapticManager that records vibrations instead of using the motor.
class RecordingHapticManager extends HapticManager {
    var played as Array<Number> = [] as Array<Number>;
    var now as Number = 0;
    var systemOn as Boolean = true;
    var throwOnVibrate as Boolean = false;
    private var _pendingEvent as Number = -1;

    function initialize(settings as SettingsService) {
        HapticManager.initialize(settings);
    }

    function isAvailable() as Boolean {
        return true;
    }

    function isSystemVibrationOn() as Boolean {
        return systemOn;
    }

    function nowMs() as Number {
        return now;
    }

    function trigger(event as Number) as Void {
        _pendingEvent = event;
        HapticManager.trigger(event);
    }

    function preview(event as Number) as Void {
        _pendingEvent = event;
        HapticManager.preview(event);
    }

    function vibrate(pattern as Array<Array<Number>>) as Void {
        if (throwOnVibrate) {
            throw new TestVibrationException();
        }
        played.add(_pendingEvent);
    }
}

class TestVibrationException extends Lang.Exception {
    function initialize() {
        Exception.initialize();
    }
}

// Phone settings held in memory.
class TestPropertyReader extends PropertyReader {
    var values as Dictionary = {};

    function initialize() {
        PropertyReader.initialize();
    }

    function read(key as String) {
        return values.hasKey(key) ? values[key] : null;
    }
}

function newTestLibrary(backend as MemoryStorageBackend, properties as TestPropertyReader) as DhikrLibraryService {
    return new DhikrLibraryService(new StorageManager(backend), properties);
}

function newTestSettings() as SettingsService {
    return new SettingsService(new StorageManager(new MemoryStorageBackend()));
}

module TestData {
    function sampleRecord(id as String) as Dictionary {
        var session = new DhikrSession(id, Constants.SESSION_QUICK, "", 33, 1796000000);
        session.addCount(20261201, -1);
        return session.toRecord(1796000100, Constants.END_ENDED);
    }
}
