import Toybox.Lang;
import Toybox.Test;

// Phase 5: Dhikr Library entries, targets, custom entries from phone
// settings, and starting Quick Count for a Dhikr.

(:test)
function testLibraryHasSevenVerifiedPresets(logger as Logger) as Boolean {
    var library = newTestLibrary(new MemoryStorageBackend(), new TestPropertyReader());
    var entries = library.entries();
    Test.assertEqual(entries.size(), 7);
    var ids = ["subhanallah", "alhamdulillah", "allahuakbar", "astaghfirullah", "tahlil", "tasbihhamd", "salawat"];
    var targets = [33, 33, 33, 100, 100, 100, 100];
    for (var i = 0; i < entries.size(); i++) {
        Test.assert(entries[i].id.equals(ids[i] as String));
        Test.assertEqual(entries[i].defaultTarget, targets[i]);
        Test.assert(entries[i].name.length() > 0);
        Test.assert(entries[i].meaning.length() > 0);
        Test.assert(entries[i].arabic != null);
        Test.assert(entries[i].arabicCounter != null);
        Test.assert(entries[i].arabicCounterDim != null);
        Test.assertEqual(entries[i].isCustom, false);
    }
    return true;
}

(:test)
function testLibraryTargetsOverrideAndReset(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var library = newTestLibrary(backend, new TestPropertyReader());
    Test.assertEqual(library.targetFor("astaghfirullah"), 100);
    Test.assertEqual(library.setTarget("astaghfirullah", 300), true);
    Test.assertEqual(library.targetFor("astaghfirullah"), 300);
    Test.assertEqual(library.hasOwnTarget("astaghfirullah"), true);
    // Survives a restart.
    var reloaded = newTestLibrary(backend, new TestPropertyReader());
    Test.assertEqual(reloaded.targetFor("astaghfirullah"), 300);
    Test.assertEqual(reloaded.resetTarget("astaghfirullah"), true);
    Test.assertEqual(reloaded.targetFor("astaghfirullah"), 100);
    Test.assertEqual(reloaded.hasOwnTarget("astaghfirullah"), false);
    return true;
}

(:test)
function testLibraryRejectsInvalidTargetsAndUnknownIds(logger as Logger) as Boolean {
    var library = newTestLibrary(new MemoryStorageBackend(), new TestPropertyReader());
    Test.assertEqual(library.setTarget("subhanallah", -1), false);
    Test.assertEqual(library.setTarget("subhanallah", Constants.MAX_TARGET + 1), false);
    Test.assertEqual(library.setTarget("unknown", 33), false);
    Test.assertEqual(library.setTarget("subhanallah", 0), true);
    Test.assertEqual(library.targetFor("subhanallah"), 0);
    Test.assertEqual(library.displayName("unknown") == null, true);
    Test.assertEqual(library.targetFor("unknown"), 0);
    return true;
}

(:test)
function testLibraryTargetSaveFailureIsReported(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var library = newTestLibrary(backend, new TestPropertyReader());
    backend.failWrites = true;
    Test.assertEqual(library.setTarget("tahlil", 33), false);
    Test.assertEqual(library.isSaveFailing(), true);
    return true;
}

(:test)
function testCustomDhikrFromPhoneSettings(logger as Logger) as Boolean {
    var properties = new TestPropertyReader();
    properties.values["custom1Name"] = "  Ya Latif  ";
    properties.values["custom1Target"] = 129;
    properties.values["custom2Name"] = "   ";
    properties.values["custom3Name"] = "A very long custom dhikr name that keeps going";
    properties.values["custom3Target"] = 0;
    var library = newTestLibrary(new MemoryStorageBackend(), properties);
    var entries = library.entries();
    Test.assertEqual(entries.size(), 9);
    var first = library.find("custom1") as Dhikr;
    Test.assert(first.name.equals("Ya Latif"));
    Test.assertEqual(first.isCustom, true);
    Test.assertEqual(first.arabic == null, true);
    Test.assertEqual(first.arabicCounter == null, true);
    Test.assertEqual(library.targetFor("custom1"), 129);
    Test.assertEqual(library.find("custom2") == null, true);
    var third = library.find("custom3") as Dhikr;
    Test.assertEqual(third.name.length(), Constants.CUSTOM_NAME_MAX);
    Test.assertEqual(third.defaultTarget, Constants.CUSTOM_DEFAULT_TARGET);
    return true;
}

(:test)
function testLibraryReloadPicksUpChangedSettings(logger as Logger) as Boolean {
    var properties = new TestPropertyReader();
    var library = newTestLibrary(new MemoryStorageBackend(), properties);
    Test.assertEqual(library.entries().size(), 7);
    properties.values["custom2Name"] = "Hasbunallah";
    library.reload();
    Test.assertEqual(library.entries().size(), 8);
    Test.assert((library.displayName("custom2") as String).equals("Hasbunallah"));
    properties.values["custom2Name"] = "";
    library.reload();
    Test.assertEqual(library.entries().size(), 7);
    return true;
}

(:test)
function testStartQuickWithDhikrUsesItsTarget(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var clock = new TestClock();
    var counting = new CountingService(new StorageManager(backend), clock, null);
    counting.startQuickWith("astaghfirullah", 100);
    var session = counting.getSession() as DhikrSession;
    Test.assert(session.dhikrId.equals("astaghfirullah"));
    Test.assertEqual(session.target, 100);
    Test.assertEqual(session.kind, Constants.SESSION_QUICK);
    // A session that already exists is never replaced.
    counting.startQuickWith("tahlil", 33);
    Test.assert((counting.getSession() as DhikrSession).dhikrId.equals("astaghfirullah"));
    return true;
}

(:test)
function testDiffersFromDistinguishesKindAndDhikr(logger as Logger) as Boolean {
    var counting = new CountingService(new StorageManager(new MemoryStorageBackend()), new TestClock(), null);
    Test.assertEqual(counting.differsFrom(Constants.SESSION_QUICK, "tahlil"), false);
    counting.startQuickWith("tahlil", 100);
    Test.assertEqual(counting.differsFrom(Constants.SESSION_QUICK, "tahlil"), false);
    Test.assertEqual(counting.differsFrom(Constants.SESSION_QUICK, null), false);
    Test.assertEqual(counting.differsFrom(Constants.SESSION_QUICK, "salawat"), true);
    Test.assertEqual(counting.differsFrom(Constants.SESSION_SALAH, null), true);
    return true;
}

(:test)
function testDhikrSessionKeepsItsIdThroughRecovery(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var clock = new TestClock();
    var store = new StorageManager(backend);
    var counting = new CountingService(store, clock, null);
    counting.startQuickWith("salawat", 100);
    counting.onViewShown();
    for (var i = 0; i < 12; i++) {
        counting.increment();
    }
    var recovered = new CountingService(store, clock, SessionRecoveryService.recover(store, clock));
    var session = recovered.getSession() as DhikrSession;
    Test.assert(session.dhikrId.equals("salawat"));
    Test.assertEqual(session.count, 12);
    Test.assertEqual(session.target, 100);
    return true;
}

(:test)
function testTrim(logger as Logger) as Boolean {
    Test.assert(TextUtils.trim("  abc  ").equals("abc"));
    Test.assert(TextUtils.trim("abc").equals("abc"));
    Test.assert(TextUtils.trim("   ").equals(""));
    Test.assert(TextUtils.trim("").equals(""));
    Test.assert(TextUtils.trim("a b").equals("a b"));
    return true;
}

(:test)
function testSplitWords(logger as Logger) as Boolean {
    var words = TextUtils.split("  Glory be   to Allah ");
    Test.assertEqual(words.size(), 4);
    Test.assert(words[0].equals("Glory"));
    Test.assert(words[3].equals("Allah"));
    return true;
}
