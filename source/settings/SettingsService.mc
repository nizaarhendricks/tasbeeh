import Toybox.Lang;

// Choices offered in Settings.
module SettingsChoices {
    function milestones() as Array<Number> {
        return [0, 10, 33, 100] as Array<Number>;
    }

    function profiles() as Array<Number> {
        return [HapticProfile.SILENT, HapticProfile.SUBTLE, HapticProfile.BALANCED, HapticProfile.FULL] as Array<Number>;
    }
}

// User settings, stored under the "settings" key. Unknown or invalid stored
// values fall back to defaults; a failed save is reported, not hidden.
class SettingsService {
    private var _store as StorageManager;
    private var _hapticProfile as Number = HapticProfile.DEFAULT;
    private var _milestoneInterval as Number = 10;
    private var _saveFailed as Boolean = false;

    function initialize(store as StorageManager) {
        _store = store;
        load();
    }

    function getHapticProfile() as Number {
        return _hapticProfile;
    }

    // 0 means milestones are off.
    function getMilestoneInterval() as Number {
        return _milestoneInterval;
    }

    function isSaveFailing() as Boolean {
        return _saveFailed;
    }

    function setHapticProfile(profile as Number) as Boolean {
        if (!isValidProfile(profile)) {
            return false;
        }
        _hapticProfile = profile;
        return save();
    }

    function setMilestoneInterval(interval as Number) as Boolean {
        if (!isValidInterval(interval)) {
            return false;
        }
        _milestoneInterval = interval;
        return save();
    }

    // ---- Internals --------------------------------------------------------

    private function load() as Void {
        var raw = _store.loadSettings();
        if (!(raw instanceof Dictionary)) {
            return;
        }
        var d = raw as Dictionary;
        var profile = d["hp"];
        if (profile instanceof Number && isValidProfile(profile as Number)) {
            _hapticProfile = profile as Number;
        }
        var interval = d["mi"];
        if (interval instanceof Number && isValidInterval(interval as Number)) {
            _milestoneInterval = interval as Number;
        }
    }

    private function save() as Boolean {
        _saveFailed = !_store.saveSettings({ "hp" => _hapticProfile, "mi" => _milestoneInterval });
        return !_saveFailed;
    }

    private function isValidProfile(profile as Number) as Boolean {
        return profile >= HapticProfile.SILENT && profile <= HapticProfile.FULL;
    }

    private function isValidInterval(interval as Number) as Boolean {
        return SettingsChoices.milestones().indexOf(interval) >= 0;
    }
}
