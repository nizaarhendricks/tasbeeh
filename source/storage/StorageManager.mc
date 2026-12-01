import Toybox.Lang;

module StorageKeys {
    const SCHEMA = "schema";
    const ACTIVE = "active";
    const QUARANTINE = "quarantine";
    const SETTINGS = "settings";
    const DHIKR_TARGETS = "dhikr-targets";
    const SESSION_CHUNK_PREFIX = "s";
}

// All persistence goes through here. Layout (see DATA_MODEL.md):
//   schema              storage schema version
//   active              the single active session, present only while it has counts
//   s<YYYYMM>_<n>       completed session records for a month, CHUNK_SIZE per key
//   quarantine          the last unreadable active-session value, kept for diagnosis
// Chunks are found by probing n = 0, 1, 2... until a key is missing, so there
// is no separate index that could fall out of step with the data.
class StorageManager {
    private var _backend as StorageBackend;

    function initialize(backend as StorageBackend) {
        _backend = backend;
    }

    // Returns false if stored data has a schema this build does not understand.
    function ensureSchema() as Boolean {
        var stored = _backend.getValue(StorageKeys.SCHEMA);
        if (stored == null) {
            return _backend.setValue(StorageKeys.SCHEMA, Constants.SCHEMA_VERSION);
        }
        return (stored instanceof Number) && (stored as Number) == Constants.SCHEMA_VERSION;
    }

    // Raw value; decoding and validation are the caller's job.
    function loadActive() {
        return _backend.getValue(StorageKeys.ACTIVE);
    }

    function saveActive(session as Dictionary) as Boolean {
        return _backend.setValue(StorageKeys.ACTIVE, session);
    }

    function clearActive() as Boolean {
        return _backend.deleteValue(StorageKeys.ACTIVE);
    }

    function quarantineActive(raw) as Boolean {
        return _backend.setValue(StorageKeys.QUARANTINE, raw);
    }

    function loadSettings() {
        return _backend.getValue(StorageKeys.SETTINGS);
    }

    function saveSettings(settings as Dictionary) as Boolean {
        return _backend.setValue(StorageKeys.SETTINGS, settings);
    }

    function loadDhikrTargets() {
        return _backend.getValue(StorageKeys.DHIKR_TARGETS);
    }

    function saveDhikrTargets(targets as Dictionary) as Boolean {
        return _backend.setValue(StorageKeys.DHIKR_TARGETS, targets);
    }

    // Appends a completed-session record to its month. One storage write:
    // either the last chunk grows, or a new chunk is created.
    function appendCompleted(record as Dictionary, monthKey as Number) as Boolean {
        var chunks = chunkCount(monthKey);
        if (chunks >= Constants.MAX_CHUNKS_PER_MONTH) {
            Log.info("Month " + monthKey + " has reached its chunk limit");
            return false;
        }
        if (chunks > 0) {
            var last = _backend.getValue(chunkKey(monthKey, chunks - 1));
            // A chunk that is not a readable array is left untouched and a new
            // chunk is started, so unreadable data is never overwritten.
            if (last instanceof Array && (last as Array).size() < Constants.CHUNK_SIZE) {
                (last as Array).add(record);
                return _backend.setValue(chunkKey(monthKey, chunks - 1), last);
            }
        }
        return _backend.setValue(chunkKey(monthKey, chunks), [record]);
    }

    // All readable completed-session records stored for the month.
    function loadCompleted(monthKey as Number) as Array<Dictionary> {
        var records = [] as Array<Dictionary>;
        var chunks = chunkCount(monthKey);
        for (var c = 0; c < chunks; c++) {
            var raw = _backend.getValue(chunkKey(monthKey, c));
            if (raw instanceof Array) {
                var items = raw as Array;
                for (var i = 0; i < items.size(); i++) {
                    if (items[i] instanceof Dictionary) {
                        records.add(items[i] as Dictionary);
                    }
                }
            }
        }
        return records;
    }

    // True if a completed record with this session id exists in the month.
    // Used by recovery to avoid finalising the same session twice.
    function containsCompleted(sessionId as String, monthKey as Number) as Boolean {
        var records = loadCompleted(monthKey);
        for (var i = 0; i < records.size(); i++) {
            var recordId = records[i]["id"];
            if (recordId instanceof String && (recordId as String).equals(sessionId)) {
                return true;
            }
        }
        return false;
    }

    function chunkCount(monthKey as Number) as Number {
        var n = 0;
        while (n < Constants.MAX_CHUNKS_PER_MONTH && _backend.getValue(chunkKey(monthKey, n)) != null) {
            n += 1;
        }
        return n;
    }

    function chunkKey(monthKey as Number, index as Number) as String {
        return StorageKeys.SESSION_CHUNK_PREFIX + monthKey.toString() + "_" + index.toString();
    }
}
