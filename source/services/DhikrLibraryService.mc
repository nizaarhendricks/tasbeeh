import Toybox.Lang;

// The Dhikr library: built-in entries, up to three custom entries from phone
// settings (D6), and the user's own target for each entry.
class DhikrLibraryService {
    private var _store as StorageManager;
    private var _properties as PropertyReader;
    private var _entries as Array<Dhikr> = [] as Array<Dhikr>;
    private var _targets as Dictionary<String, Number> = {} as Dictionary<String, Number>;
    private var _saveFailed as Boolean = false;

    function initialize(store as StorageManager, properties as PropertyReader) {
        _store = store;
        _properties = properties;
        loadTargets();
        reload();
    }

    // Rebuilds the list; called at start-up and when phone settings change.
    function reload() as Void {
        var entries = DhikrCatalog.presets();
        for (var slot = 1; slot <= Constants.CUSTOM_DHIKR_SLOTS; slot++) {
            var custom = customEntry(slot);
            if (custom != null) {
                entries.add(custom);
            }
        }
        _entries = entries;
    }

    function entries() as Array<Dhikr> {
        return _entries;
    }

    function find(id as String) as Dhikr? {
        for (var i = 0; i < _entries.size(); i++) {
            if (_entries[i].id.equals(id)) {
                return _entries[i];
            }
        }
        return null;
    }

    function displayName(id as String) as String? {
        var entry = find(id);
        return (entry == null) ? null : entry.name;
    }

    // The user's own target if set, otherwise the entry's default.
    function targetFor(id as String) as Number {
        var own = _targets[id];
        if (own != null) {
            return own as Number;
        }
        var entry = find(id);
        return (entry == null) ? 0 : entry.defaultTarget;
    }

    function hasOwnTarget(id as String) as Boolean {
        return _targets.hasKey(id);
    }

    // 0 means no target. Returns false for invalid values or a failed save.
    function setTarget(id as String, target as Number) as Boolean {
        if (find(id) == null || target < 0 || target > Constants.MAX_TARGET) {
            return false;
        }
        _targets[id] = target;
        return saveTargets();
    }

    function resetTarget(id as String) as Boolean {
        if (!_targets.hasKey(id)) {
            return true;
        }
        _targets.remove(id);
        return saveTargets();
    }

    function isSaveFailing() as Boolean {
        return _saveFailed;
    }

    // ---- Internals --------------------------------------------------------

    private function customEntry(slot as Number) as Dhikr? {
        var rawName = _properties.getString("custom" + slot + "Name");
        if (rawName == null) {
            return null;
        }
        var name = TextUtils.trim(rawName);
        if (name.length() == 0) {
            return null;
        }
        if (name.length() > Constants.CUSTOM_NAME_MAX) {
            name = name.substring(0, Constants.CUSTOM_NAME_MAX) as String;
        }
        var target = _properties.getNumber("custom" + slot + "Target");
        if (target == null || target < 1 || target > Constants.MAX_TARGET) {
            target = Constants.CUSTOM_DEFAULT_TARGET;
        }
        return new Dhikr("custom" + slot, name, "", null, null, null, target, true);
    }

    private function loadTargets() as Void {
        var raw = _store.loadDhikrTargets();
        if (!(raw instanceof Dictionary)) {
            return;
        }
        var keys = (raw as Dictionary).keys();
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i];
            var value = (raw as Dictionary)[key];
            if (key instanceof String && value instanceof Number
                    && (value as Number) >= 0 && (value as Number) <= Constants.MAX_TARGET) {
                _targets[key as String] = value as Number;
            }
        }
    }

    private function saveTargets() as Boolean {
        _saveFailed = !_store.saveDhikrTargets(_targets);
        return !_saveFailed;
    }
}
