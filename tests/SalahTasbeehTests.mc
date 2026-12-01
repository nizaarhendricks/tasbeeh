import Toybox.Lang;
import Toybox.Test;

// Phase 3: Salah Tasbeeh sequence, undo across stages, restarts, recovery
// and the single completion record.

(:test)
function testSalahStartsAtSubhanAllahZero(logger as Logger) as Boolean {
    var f = new SalahFixture();
    Test.assertEqual(f.salah.stageIndex(), 0);
    Test.assertEqual(f.salah.stageCount(), 0);
    Test.assertEqual(f.session().kind, Constants.SESSION_SALAH);
    Test.assertEqual(f.session().target, 99);
    return true;
}

(:test)
function testSalahFirst33AdvancesToAlhamdulillah(logger as Logger) as Boolean {
    var f = new SalahFixture();
    Test.assertEqual(f.press(32), CountResult.OK);
    Test.assertEqual(f.salah.stageIndex(), 0);
    Test.assertEqual(f.salah.stageCount(), 32);
    Test.assertEqual(f.press(1), CountResult.STAGE_COMPLETE);
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.stageCount(), 0);
    Test.assertEqual(f.press(1), CountResult.OK);
    Test.assertEqual(f.salah.stageCount(), 1);
    return true;
}

(:test)
function testSalahSecond33AdvancesToAllahuAkbar(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(65);
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.stageCount(), 32);
    Test.assertEqual(f.press(1), CountResult.STAGE_COMPLETE);
    Test.assertEqual(f.salah.stageIndex(), 2);
    Test.assertEqual(f.salah.stageCount(), 0);
    return true;
}

(:test)
function testSalahFull99SavesExactlyOneCompletionRecord(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.clock.advance(5);
    Test.assertEqual(f.press(98), CountResult.OK);
    Test.assertEqual(f.press(1), CountResult.SESSION_COMPLETE);
    Test.assertEqual(f.salah.hasSession(), false);
    var records = f.completed();
    Test.assertEqual(records.size(), 1);
    Test.assertEqual(records[0]["why"], Constants.END_COMPLETED);
    Test.assertEqual(records[0]["po"], 99);
    Test.assertEqual(records[0]["c"], 99);
    var phrases = records[0]["ph"] as Array;
    Test.assertEqual(phrases[0], 33);
    Test.assertEqual(phrases[1], 33);
    Test.assertEqual(phrases[2], 33);
    Test.assertEqual(f.counting.getLastCompletedDuration(), 5);
    // Further presses cannot add to or duplicate the completed session.
    Test.assertEqual(f.salah.increment(), CountResult.NO_SESSION);
    f.reopen();
    Test.assertEqual(f.salah.hasSession(), false);
    Test.assertEqual(f.completed().size(), 1);
    return true;
}

(:test)
function testSalahUndoAt33ReturnsToPreviousStageAt32(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(33);
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.undo(), CountResult.OK);
    Test.assertEqual(f.salah.stageIndex(), 0);
    Test.assertEqual(f.salah.stageCount(), 32);
    Test.assertEqual(f.session().phrases[0], 32);
    Test.assertEqual(f.session().phrases[1], 0);
    return true;
}

(:test)
function testSalahUndoWithinStageStaysInStage(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(35);
    Test.assertEqual(f.salah.undo(), CountResult.OK);
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.stageCount(), 1);
    Test.assertEqual(f.session().phrases[1], 1);
    return true;
}

(:test)
function testSalahUndoAtStartDoesNothing(logger as Logger) as Boolean {
    var f = new SalahFixture();
    Test.assertEqual(f.salah.undo(), CountResult.NOTHING_TO_UNDO);
    Test.assertEqual(f.salah.stageCount(), 0);
    return true;
}

(:test)
function testSalahPauseAndResume(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(10);
    f.counting.pause();
    Test.assertEqual(f.salah.increment(), CountResult.PAUSED);
    Test.assertEqual(f.salah.undo(), CountResult.PAUSED);
    Test.assertEqual(f.salah.stageCount(), 10);
    f.counting.resume();
    Test.assertEqual(f.salah.increment(), CountResult.OK);
    Test.assertEqual(f.salah.stageCount(), 11);
    return true;
}

(:test)
function testSalahRestartStageKeepsRecitations(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(43);
    Test.assertEqual(f.salah.restartStage(), true);
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.stageCount(), 0);
    Test.assertEqual(f.counting.getRecited(), 43);
    Test.assertEqual(f.session().phrases[1], 10);
    // Counting continues normally in the same stage.
    Test.assertEqual(f.press(33), CountResult.STAGE_COMPLETE);
    Test.assertEqual(f.salah.stageIndex(), 2);
    Test.assertEqual(f.counting.getRecited(), 76);
    return true;
}

(:test)
function testSalahRestartSessionRecordsProgressAndStartsOver(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(45);
    Test.assertEqual(f.salah.restartSession(), true);
    Test.assertEqual(f.salah.stageIndex(), 0);
    Test.assertEqual(f.salah.stageCount(), 0);
    Test.assertEqual(f.session().phrases[0], 0);
    var records = f.completed();
    Test.assertEqual(records.size(), 1);
    Test.assertEqual(records[0]["c"], 45);
    Test.assertEqual(records[0]["why"], Constants.END_RESET);
    return true;
}

(:test)
function testSalahRecoveryRestoresExactStage(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(45);
    f.counting.pause();
    f.reopen();
    Test.assertEqual(f.salah.hasSession(), true);
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.stageCount(), 12);
    Test.assertEqual(f.salah.isPaused(), true);
    Test.assertEqual(f.session().phrases[0], 33);
    Test.assertEqual(f.session().phrases[1], 12);
    return true;
}

(:test)
function testSalahRecoveryAfterRestartStageKeepsPosition(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(40);
    f.salah.restartStage();
    f.reopen();
    Test.assertEqual(f.salah.stageIndex(), 1);
    Test.assertEqual(f.salah.stageCount(), 0);
    Test.assertEqual(f.counting.getRecited(), 40);
    return true;
}

(:test)
function testSalahCompletionSaveFailureRetries(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(98);
    f.backend.failWrites = true;
    Test.assertEqual(f.press(1), CountResult.SAVE_FAILED);
    Test.assertEqual(f.salah.hasSession(), true);
    Test.assertEqual(f.salah.isSaveFailing(), true);
    f.backend.failWrites = false;
    // Pressing again retries the completion without adding a count.
    Test.assertEqual(f.press(1), CountResult.SESSION_COMPLETE);
    Test.assertEqual(f.completed().size(), 1);
    Test.assertEqual(f.completed()[0]["c"], 99);
    return true;
}

(:test)
function testSalahMidnightSplitsDaysAcrossStages(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.clock.dateKey = 20261201;
    f.press(40);
    f.clock.dateKey = 20261202;
    f.press(59);
    var record = f.completed()[0];
    var days = record["dy"] as Dictionary;
    Test.assertEqual(days[20261201], 40);
    Test.assertEqual(days[20261202], 59);
    return true;
}

(:test)
function testSalahTargetCannotBeChanged(logger as Logger) as Boolean {
    var f = new SalahFixture();
    Test.assertEqual(f.counting.setTarget(33), false);
    Test.assertEqual(f.session().target, 99);
    return true;
}

(:test)
function testEmptySessionOfOtherKindIsDiscarded(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.discardIfEmpty();
    Test.assertEqual(f.service.getSession() == null, true);
    f.service.startOrResume(Constants.SESSION_SALAH);
    Test.assertEqual((f.service.getSession() as DhikrSession).kind, Constants.SESSION_SALAH);
    return true;
}

(:test)
function testActiveSessionOfOtherKindIsNotReplaced(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.incrementTimes(5);
    f.service.startOrResume(Constants.SESSION_SALAH);
    var s = f.service.getSession() as DhikrSession;
    Test.assertEqual(s.kind, Constants.SESSION_QUICK);
    Test.assertEqual(s.count, 5);
    return true;
}

(:test)
function testSalahCodecValidatesPhrasesAndPosition(logger as Logger) as Boolean {
    var f = new SalahFixture();
    f.press(40);
    var good = f.session().toDict();
    Test.assertEqual(DhikrSessionCodec.decode(good) != null, true);

    var badPhrases = f.session().toDict();
    badPhrases["ph"] = [33, 6, 0];
    Test.assertEqual(DhikrSessionCodec.decode(badPhrases) == null, true);

    var badPosition = f.session().toDict();
    badPosition["po"] = 120;
    Test.assertEqual(DhikrSessionCodec.decode(badPosition) == null, true);

    var aheadOfRecitations = f.session().toDict();
    aheadOfRecitations["po"] = 41;
    Test.assertEqual(DhikrSessionCodec.decode(aheadOfRecitations) == null, true);
    return true;
}

(:test)
function testQuickSessionFromVersion020StillLoads(logger as Logger) as Boolean {
    // 0.2.0 stored Quick Count sessions without "po" and "ph".
    var legacy = {
        "id" => "legacy", "ki" => Constants.SESSION_QUICK, "dh" => "", "tg" => 33, "c" => 18,
        "st" => Constants.STATUS_RUNNING, "ss" => 1796000000, "us" => 1796000100, "du" => 60,
        "dy" => { 20261201 => 18 }
    };
    var session = DhikrSessionCodec.decode(legacy) as DhikrSession;
    Test.assertEqual(session.count, 18);
    Test.assertEqual(session.position, 18);
    Test.assertEqual(session.phrases.size(), 0);
    return true;
}

(:test)
function testFormatDuration(logger as Logger) as Boolean {
    Test.assert(NumberUtils.formatDuration(0).equals("0:00"));
    Test.assert(NumberUtils.formatDuration(75).equals("1:15"));
    Test.assert(NumberUtils.formatDuration(3725).equals("1:02:05"));
    Test.assert(NumberUtils.formatDuration(-5).equals("0:00"));
    return true;
}
