import Toybox.Lang;
import Toybox.Test;

// Phase 4: vibration patterns, profiles, event mapping, priority, the
// manager's failure handling, and settings persistence.

(:test)
function testPatternsRespectPlatformLimits(logger as Logger) as Boolean {
    for (var event = 0; event < HapticEvent.COUNT_OF_EVENTS; event++) {
        var pattern = HapticPolicy.patternFor(event);
        Test.assertMessage(pattern.size() >= 1 && pattern.size() <= 8, "Pattern size for event " + event);
        for (var i = 0; i < pattern.size(); i++) {
            Test.assert(pattern[i][0] >= 0 && pattern[i][0] <= 100);
            Test.assert(pattern[i][1] > 0 && pattern[i][1] <= 1000);
        }
        // Every pattern starts and ends with a pulse, not a pause.
        Test.assert(pattern[0][0] > 0);
        Test.assert(pattern[pattern.size() - 1][0] > 0);
    }
    return true;
}

(:test)
function testPatternsAreDistinctByRhythm(logger as Logger) as Boolean {
    var events = [HapticEvent.COUNT, HapticEvent.MILESTONE, HapticEvent.STAGE_COMPLETE,
        HapticEvent.SESSION_COMPLETE, HapticEvent.UNDO, HapticEvent.ERROR, HapticEvent.RESUMED];
    var rhythms = [] as Array<String>;
    for (var e = 0; e < events.size(); e++) {
        var pattern = HapticPolicy.patternFor(events[e] as Number);
        var rhythm = "";
        for (var i = 0; i < pattern.size(); i++) {
            rhythm += pattern[i][1].toString() + (pattern[i][0] > 0 ? "on " : "off ");
        }
        for (var r = 0; r < rhythms.size(); r++) {
            Test.assertMessage(!rhythms[r].equals(rhythm), "Two events share a rhythm: " + rhythm);
        }
        rhythms.add(rhythm);
    }
    return true;
}

(:test)
function testSessionCompleteIsLongestAndStrongest(logger as Logger) as Boolean {
    var session = HapticPolicy.totalDurationMs(HapticPolicy.patternFor(HapticEvent.SESSION_COMPLETE));
    for (var event = 0; event < HapticEvent.COUNT_OF_EVENTS; event++) {
        if (event != HapticEvent.SESSION_COMPLETE) {
            Test.assert(HapticPolicy.totalDurationMs(HapticPolicy.patternFor(event)) < session);
            Test.assert(HapticPolicy.priorityOf(event) < HapticPolicy.priorityOf(HapticEvent.SESSION_COMPLETE));
        }
    }
    return true;
}

(:test)
function testProfilesEnableTheRightEvents(logger as Logger) as Boolean {
    for (var event = 0; event < HapticEvent.COUNT_OF_EVENTS; event++) {
        Test.assertEqual(HapticPolicy.isEnabled(event, HapticProfile.SILENT), false);
        Test.assertEqual(HapticPolicy.isEnabled(event, HapticProfile.FULL), true);
    }
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.STAGE_COMPLETE, HapticProfile.SUBTLE), true);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.SESSION_COMPLETE, HapticProfile.SUBTLE), true);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.TARGET_REACHED, HapticProfile.SUBTLE), true);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.COUNT, HapticProfile.SUBTLE), false);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.UNDO, HapticProfile.SUBTLE), false);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.COUNT, HapticProfile.BALANCED), true);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.UNDO, HapticProfile.BALANCED), true);
    Test.assertEqual(HapticPolicy.isEnabled(HapticEvent.MILESTONE, HapticProfile.BALANCED), false);
    return true;
}

(:test)
function testCountResultsMapToEvents(logger as Logger) as Boolean {
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.OK, 7, 10), HapticEvent.COUNT);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.OK, 10, 10), HapticEvent.MILESTONE);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.OK, 20, 10), HapticEvent.MILESTONE);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.OK, 10, 0), HapticEvent.COUNT);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.TARGET_REACHED, 30, 10), HapticEvent.TARGET_REACHED);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.STAGE_COMPLETE, 0, 10), HapticEvent.STAGE_COMPLETE);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.SESSION_COMPLETE, 99, 33), HapticEvent.SESSION_COMPLETE);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.PAUSED, 5, 10), HapticEvent.ERROR);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.LIMIT, 5, 10), HapticEvent.ERROR);
    Test.assertEqual(HapticPolicy.eventForCount(CountResult.SAVE_FAILED, 99, 10), HapticEvent.ERROR);
    Test.assertEqual(HapticPolicy.eventForUndo(CountResult.OK), HapticEvent.UNDO);
    Test.assertEqual(HapticPolicy.eventForUndo(CountResult.NOTHING_TO_UNDO), HapticEvent.ERROR);
    return true;
}

(:test)
function testCompletionIsNotCutOffByCounts(logger as Logger) as Boolean {
    var h = new RecordingHapticManager(newTestSettings());
    h.now = 1000;
    h.trigger(HapticEvent.SESSION_COMPLETE);
    h.now = 1200;
    h.trigger(HapticEvent.COUNT);
    Test.assertEqual(h.played.size(), 1);
    // Once the completion pattern has finished, counts vibrate again.
    h.now = 1000 + HapticPolicy.totalDurationMs(HapticPolicy.patternFor(HapticEvent.SESSION_COMPLETE)) + 1;
    h.trigger(HapticEvent.COUNT);
    Test.assertEqual(h.played.size(), 2);
    return true;
}

(:test)
function testCompletionInterruptsACount(logger as Logger) as Boolean {
    var h = new RecordingHapticManager(newTestSettings());
    h.now = 1000;
    h.trigger(HapticEvent.COUNT);
    h.now = 1010;
    h.trigger(HapticEvent.STAGE_COMPLETE);
    Test.assertEqual(h.played.size(), 2);
    Test.assertEqual(h.played[1], HapticEvent.STAGE_COMPLETE);
    return true;
}

(:test)
function testSilentProfileAndSystemSettingAreRespected(logger as Logger) as Boolean {
    var settings = newTestSettings();
    var h = new RecordingHapticManager(settings);
    settings.setHapticProfile(HapticProfile.SILENT);
    h.onCount(CountResult.OK, 1);
    h.onCount(CountResult.SESSION_COMPLETE, 99);
    Test.assertEqual(h.played.size(), 0);
    settings.setHapticProfile(HapticProfile.FULL);
    h.systemOn = false;
    h.onCount(CountResult.OK, 2);
    Test.assertEqual(h.played.size(), 0);
    // Preview ignores the profile but still respects the watch's own setting.
    settings.setHapticProfile(HapticProfile.SILENT);
    h.systemOn = true;
    h.now = 5000;
    h.preview(HapticEvent.MILESTONE);
    Test.assertEqual(h.played.size(), 1);
    return true;
}

(:test)
function testVibrationFailureNeverInterruptsCounting(logger as Logger) as Boolean {
    var f = new CountingFixture();
    var h = new RecordingHapticManager(newTestSettings());
    h.throwOnVibrate = true;
    for (var i = 0; i < 5; i++) {
        var result = f.service.increment();
        h.onCount(result, f.service.getCount());
    }
    Test.assertEqual(f.service.getCount(), 5);
    Test.assertEqual(h.played.size(), 0);
    return true;
}

(:test)
function testCountingWorksWithVibrationOff(logger as Logger) as Boolean {
    var f = new CountingFixture();
    var settings = newTestSettings();
    settings.setHapticProfile(HapticProfile.SILENT);
    var h = new RecordingHapticManager(settings);
    f.service.setTarget(33);
    for (var i = 0; i < 33; i++) {
        h.onCount(f.service.increment(), f.service.getCount());
    }
    Test.assertEqual(f.service.getCount(), 33);
    Test.assertEqual(h.played.size(), 0);
    return true;
}

(:test)
function testSettingsDefaultsAndPersistence(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var settings = new SettingsService(new StorageManager(backend));
    Test.assertEqual(settings.getHapticProfile(), HapticProfile.FULL);
    Test.assertEqual(settings.getMilestoneInterval(), 10);
    Test.assertEqual(settings.setHapticProfile(HapticProfile.SUBTLE), true);
    Test.assertEqual(settings.setMilestoneInterval(33), true);
    var reloaded = new SettingsService(new StorageManager(backend));
    Test.assertEqual(reloaded.getHapticProfile(), HapticProfile.SUBTLE);
    Test.assertEqual(reloaded.getMilestoneInterval(), 33);
    return true;
}

(:test)
function testSettingsRejectInvalidValues(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    backend.data["settings"] = { "hp" => 9, "mi" => 7 };
    var settings = new SettingsService(new StorageManager(backend));
    Test.assertEqual(settings.getHapticProfile(), HapticProfile.FULL);
    Test.assertEqual(settings.getMilestoneInterval(), 10);
    Test.assertEqual(settings.setHapticProfile(-1), false);
    Test.assertEqual(settings.setMilestoneInterval(5), false);
    Test.assertEqual(settings.getMilestoneInterval(), 10);
    return true;
}

(:test)
function testSettingsSaveFailureIsReported(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var settings = new SettingsService(new StorageManager(backend));
    backend.failWrites = true;
    Test.assertEqual(settings.setHapticProfile(HapticProfile.BALANCED), false);
    Test.assertEqual(settings.isSaveFailing(), true);
    backend.failWrites = false;
    Test.assertEqual(settings.setHapticProfile(HapticProfile.BALANCED), true);
    Test.assertEqual(settings.isSaveFailing(), false);
    return true;
}

(:test)
function testDhikrTextDefaultsToArabicOnlyAndPersists(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var settings = new SettingsService(new StorageManager(backend));
    Test.assertEqual(settings.getDhikrText(), DhikrText.ARABIC_ONLY);
    Test.assertEqual(settings.showsTransliteration(), false);
    Test.assertEqual(settings.setDhikrText(DhikrText.ARABIC_AND_LATIN), true);
    var reloaded = new SettingsService(new StorageManager(backend));
    Test.assertEqual(reloaded.showsTransliteration(), true);
    Test.assertEqual(reloaded.setDhikrText(7), false);
    Test.assertEqual(reloaded.getDhikrText(), DhikrText.ARABIC_AND_LATIN);
    // Settings saved before 0.5.0 have no "dt": default applies.
    backend.data["settings"] = { "hp" => HapticProfile.FULL, "mi" => 10 };
    Test.assertEqual(new SettingsService(new StorageManager(backend)).getDhikrText(), DhikrText.ARABIC_ONLY);
    return true;
}
