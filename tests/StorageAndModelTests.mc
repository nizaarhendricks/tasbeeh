import Toybox.Lang;
import Toybox.Test;

// Phase 2: storage layout, session codec, target editor and helpers.

(:test)
function testCompletedRecordsChunkAtSixteen(logger as Logger) as Boolean {
    var store = new StorageManager(new MemoryStorageBackend());
    for (var i = 0; i < 17; i++) {
        Test.assertEqual(store.appendCompleted(TestData.sampleRecord("r" + i), 202612), true);
    }
    Test.assertEqual(store.chunkCount(202612), 2);
    Test.assertEqual(store.loadCompleted(202612).size(), 17);
    Test.assertEqual(store.containsCompleted("r16", 202612), true);
    Test.assertEqual(store.containsCompleted("r0", 202612), true);
    Test.assertEqual(store.containsCompleted("missing", 202612), false);
    Test.assertEqual(store.loadCompleted(202611).size(), 0);
    return true;
}

(:test)
function testUnreadableChunkIsNeverOverwritten(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var store = new StorageManager(backend);
    backend.data["s202612_0"] = "garbage";
    Test.assertEqual(store.appendCompleted(TestData.sampleRecord("a"), 202612), true);
    Test.assert(backend.data["s202612_0"] instanceof String);
    Test.assertEqual(store.loadCompleted(202612).size(), 1);
    return true;
}

(:test)
function testSchemaInitialisedAndUnknownVersionRejected(logger as Logger) as Boolean {
    var backend = new MemoryStorageBackend();
    var store = new StorageManager(backend);
    Test.assertEqual(store.ensureSchema(), true);
    Test.assertEqual(backend.data["schema"], Constants.SCHEMA_VERSION);
    Test.assertEqual(store.ensureSchema(), true);
    backend.data["schema"] = Constants.SCHEMA_VERSION + 1;
    Test.assertEqual(store.ensureSchema(), false);
    return true;
}

(:test)
function testCodecRoundTrip(logger as Logger) as Boolean {
    var original = new DhikrSession("abc", Constants.SESSION_QUICK, "subhanallah", 33, 1796000000);
    original.addCount(20261201, -1);
    original.addCount(20261202, -1);
    original.status = Constants.STATUS_PAUSED;
    original.durationSec = 42;
    var decoded = DhikrSessionCodec.decode(original.toDict()) as DhikrSession;
    Test.assert(decoded.id.equals("abc"));
    Test.assert(decoded.dhikrId.equals("subhanallah"));
    Test.assertEqual(decoded.count, 2);
    Test.assertEqual(decoded.target, 33);
    Test.assertEqual(decoded.isPaused(), true);
    Test.assertEqual(decoded.durationSec, 42);
    Test.assertEqual(decoded.days[20261202], 1);
    return true;
}

(:test)
function testCodecDerivesCountFromDayBuckets(logger as Logger) as Boolean {
    var dict = new DhikrSession("x", Constants.SESSION_QUICK, "", 0, 1796000000).toDict();
    dict["c"] = 99;
    dict["dy"] = { 20261201 => 5 };
    Test.assertEqual((DhikrSessionCodec.decode(dict) as DhikrSession).count, 5);
    return true;
}

(:test)
function testCodecRejectsMalformedValues(logger as Logger) as Boolean {
    var base = new DhikrSession("x", Constants.SESSION_QUICK, "", 0, 1796000000).toDict();
    Test.assertEqual(DhikrSessionCodec.decode(null) == null, true);
    Test.assertEqual(DhikrSessionCodec.decode("text") == null, true);

    var badBucket = new DhikrSession("x", Constants.SESSION_QUICK, "", 0, 1796000000).toDict();
    badBucket["dy"] = { 20261201 => 0 };
    Test.assertEqual(DhikrSessionCodec.decode(badBucket) == null, true);

    var badDate = new DhikrSession("x", Constants.SESSION_QUICK, "", 0, 1796000000).toDict();
    badDate["dy"] = { 12345 => 3 };
    Test.assertEqual(DhikrSessionCodec.decode(badDate) == null, true);

    base["tg"] = -5;
    Test.assertEqual(DhikrSessionCodec.decode(base) == null, true);
    return true;
}

(:test)
function testTargetEditorDigitsAndValue(logger as Logger) as Boolean {
    var editor = new TargetEditor(33);
    Test.assertEqual(editor.value(), 33);
    Test.assertEqual(editor.digitAt(3), 3);
    editor.increase();
    Test.assertEqual(editor.value(), 10033);
    editor.decrease();
    editor.decrease();
    Test.assertEqual(editor.digitAt(0), 9);
    Test.assertEqual(editor.back(), false);
    for (var i = 0; i < 4; i++) {
        Test.assertEqual(editor.advance(), false);
    }
    Test.assertEqual(editor.advance(), true);
    return true;
}

(:test)
function testTargetEditorClampsAndRejectsZero(logger as Logger) as Boolean {
    Test.assertEqual(new TargetEditor(0).value(), 1);
    Test.assertEqual(new TargetEditor(500000).value(), Constants.MAX_TARGET);
    var editor = new TargetEditor(1);
    for (var i = 0; i < 4; i++) {
        editor.advance();
    }
    editor.decrease();
    Test.assertEqual(editor.value(), 0);
    Test.assertEqual(editor.isValid(), false);
    return true;
}

(:test)
function testFormatThousands(logger as Logger) as Boolean {
    Test.assert(NumberUtils.formatThousands(0).equals("0"));
    Test.assert(NumberUtils.formatThousands(999).equals("999"));
    Test.assert(NumberUtils.formatThousands(1000).equals("1,000"));
    Test.assert(NumberUtils.formatThousands(1234567).equals("1,234,567"));
    Test.assert(NumberUtils.formatThousands(-1205).equals("-1,205"));
    return true;
}

(:test)
function testDateKeys(logger as Logger) as Boolean {
    Test.assertEqual(DateUtils.composeDateKey(2026, 12, 1), 20261201);
    Test.assertEqual(DateUtils.monthKeyOf(20261201), 202612);
    Test.assertEqual(DateUtils.isValidDateKey(20261231), true);
    Test.assertEqual(DateUtils.isValidDateKey(20261301), false);
    Test.assertEqual(DateUtils.isValidDateKey(20261200), false);
    return true;
}
