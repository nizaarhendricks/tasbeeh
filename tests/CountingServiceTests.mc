import Toybox.Lang;
import Toybox.Test;

// Phase 2: Quick Count behaviour, persistence and recovery.

(:test)
function testIncrementFromZero(logger as Logger) as Boolean {
    var f = new CountingFixture();
    Test.assertEqual(f.service.getCount(), 0);
    Test.assertEqual(f.service.increment(), CountResult.OK);
    Test.assertEqual(f.service.getCount(), 1);
    return true;
}

(:test)
function testTargetReachedExactlyAt33ThenContinues(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(33);
    Test.assertEqual(f.incrementTimes(32), CountResult.OK);
    Test.assertEqual(f.service.getRemaining(), 1);
    Test.assertEqual(f.service.increment(), CountResult.TARGET_REACHED);
    Test.assertEqual(f.service.increment(), CountResult.OK);
    Test.assertEqual(f.service.getCount(), 34);
    Test.assertEqual(f.service.getRemaining(), 0);
    return true;
}

(:test)
function testIncrementTo100(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(100);
    Test.assertEqual(f.incrementTimes(100), CountResult.TARGET_REACHED);
    Test.assertEqual(f.service.getCount(), 100);
    return true;
}

(:test)
function testUndo(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.incrementTimes(3);
    Test.assertEqual(f.service.undo(), CountResult.OK);
    Test.assertEqual(f.service.getCount(), 2);
    return true;
}

(:test)
function testUndoAtZeroDoesNothing(logger as Logger) as Boolean {
    var f = new CountingFixture();
    Test.assertEqual(f.service.undo(), CountResult.NOTHING_TO_UNDO);
    Test.assertEqual(f.service.getCount(), 0);
    return true;
}

(:test)
function testPauseBlocksCountingAndResumeRestores(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.increment();
    f.service.pause();
    Test.assertEqual(f.service.isPaused(), true);
    Test.assertEqual(f.service.increment(), CountResult.PAUSED);
    Test.assertEqual(f.service.undo(), CountResult.PAUSED);
    Test.assertEqual(f.service.getCount(), 1);
    f.service.resume();
    Test.assertEqual(f.service.increment(), CountResult.OK);
    Test.assertEqual(f.service.getCount(), 2);
    return true;
}

(:test)
function testCustomTargetValidation(logger as Logger) as Boolean {
    var f = new CountingFixture();
    Test.assertEqual(f.service.setTarget(250), true);
    Test.assertEqual(f.service.getTarget(), 250);
    Test.assertEqual(f.service.setTarget(Constants.MAX_TARGET), true);
    Test.assertEqual(f.service.setTarget(Constants.MAX_TARGET + 1), false);
    Test.assertEqual(f.service.setTarget(-1), false);
    Test.assertEqual(f.service.getTarget(), Constants.MAX_TARGET);
    Test.assertEqual(f.service.setTarget(0), true);
    Test.assertEqual(f.service.getTarget(), 0);
    return true;
}

(:test)
function testCountLimitStopsAtMaximum(logger as Logger) as Boolean {
    var f = new CountingFixture();
    var session = f.service.getSession() as DhikrSession;
    session.count = Constants.MAX_COUNT - 1;
    session.position = Constants.MAX_COUNT - 1;
    session.days[f.clock.dateKey] = Constants.MAX_COUNT - 1;
    Test.assertEqual(f.service.increment(), CountResult.OK);
    Test.assertEqual(f.service.increment(), CountResult.LIMIT);
    Test.assertEqual(f.service.getCount(), Constants.MAX_COUNT);
    return true;
}

(:test)
function testResetKeepsCountsAsRecordAndKeepsTarget(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(100);
    f.incrementTimes(5);
    Test.assertEqual(f.service.reset(), true);
    Test.assertEqual(f.service.getCount(), 0);
    Test.assertEqual(f.service.getTarget(), 100);
    var records = f.completed();
    Test.assertEqual(records.size(), 1);
    Test.assertEqual(records[0]["c"], 5);
    Test.assertEqual(records[0]["why"], Constants.END_RESET);
    Test.assertEqual(f.storedActive() == null, true);
    return true;
}

(:test)
function testEndSessionSavesExactlyOneRecord(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.incrementTimes(7);
    Test.assertEqual(f.service.endSession(), true);
    Test.assertEqual(f.service.getSession() == null, true);
    Test.assertEqual(f.completed().size(), 1);
    Test.assertEqual(f.completed()[0]["why"], Constants.END_ENDED);
    Test.assertEqual(f.storedActive() == null, true);
    return true;
}

(:test)
function testEmptySessionIsDiscardedNotRecorded(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(33);
    f.service.leaveCounter();
    Test.assertEqual(f.service.getSession() == null, true);
    Test.assertEqual(f.completed().size(), 0);
    Test.assertEqual(f.storedActive() == null, true);
    return true;
}

(:test)
function testActiveSessionSavedOnEveryCount(logger as Logger) as Boolean {
    var f = new CountingFixture();
    for (var i = 1; i <= 5; i++) {
        f.service.increment();
        var active = f.storedActive() as Dictionary;
        Test.assertEqual(active["c"], i);
    }
    f.service.undo();
    Test.assertEqual((f.storedActive() as Dictionary)["c"], 4);
    return true;
}

(:test)
function testRecoveryRestoresExactCountTargetAndPause(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(33);
    f.incrementTimes(18);
    f.service.pause();
    // No onAppStop: simulates a crash after the last count.
    var recovered = f.reopen();
    Test.assertEqual(recovered.getCount(), 18);
    Test.assertEqual(recovered.getTarget(), 33);
    Test.assertEqual(recovered.isPaused(), true);
    recovered.resume();
    Test.assertEqual(recovered.increment(), CountResult.OK);
    Test.assertEqual(recovered.getCount(), 19);
    return true;
}

(:test)
function testUndoToZeroLeavesNothingToRecover(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.increment();
    f.service.undo();
    Test.assertEqual(f.storedActive() == null, true);
    Test.assertEqual(f.reopen().getSession() == null, true);
    return true;
}

(:test)
function testRecoveryDoesNotDuplicateFinalisedSession(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.incrementTimes(5);
    // Simulate the app stopping after the completed record was written but
    // before the active value was cleared.
    var session = f.service.getSession() as DhikrSession;
    f.store.appendCompleted(session.toRecord(f.clock.now, Constants.END_ENDED), f.clock.dateKey / 100);
    Test.assertEqual(f.storedActive() != null, true);
    var recovered = f.reopen();
    Test.assertEqual(recovered.getSession() == null, true);
    Test.assertEqual(f.storedActive() == null, true);
    Test.assertEqual(f.completed().size(), 1);
    return true;
}

(:test)
function testUnreadableActiveIsQuarantined(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.backend.data["active"] = { "id" => 5 };
    var recovered = f.reopen();
    Test.assertEqual(recovered.getSession() == null, true);
    Test.assertEqual(f.storedActive() == null, true);
    Test.assertEqual(f.backend.data.hasKey("quarantine"), true);
    return true;
}

(:test)
function testMidnightSplitsBucketsAndUndoTakesLatestDay(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.clock.dateKey = 20261201;
    f.incrementTimes(2);
    f.clock.dateKey = 20261202;
    f.incrementTimes(3);
    var session = f.service.getSession() as DhikrSession;
    Test.assertEqual(session.days[20261201], 2);
    Test.assertEqual(session.days[20261202], 3);
    for (var i = 0; i < 3; i++) {
        f.service.undo();
    }
    Test.assertEqual(session.days.hasKey(20261202), false);
    Test.assertEqual(session.days[20261201], 2);
    f.service.undo();
    Test.assertEqual(session.days[20261201], 1);
    Test.assertEqual(f.service.getCount(), 1);
    return true;
}

(:test)
function testSaveFailureIsReportedAndClearsWhenSaved(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.increment();
    f.backend.failWrites = true;
    f.service.increment();
    Test.assertEqual(f.service.getCount(), 2);
    Test.assertEqual(f.service.isSaveFailing(), true);
    f.backend.failWrites = false;
    f.service.increment();
    Test.assertEqual(f.service.isSaveFailing(), false);
    Test.assertEqual((f.storedActive() as Dictionary)["c"], 3);
    return true;
}

(:test)
function testEndSessionFailureKeepsSession(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.incrementTimes(4);
    f.backend.failWrites = true;
    Test.assertEqual(f.service.endSession(), false);
    Test.assertEqual(f.service.getCount(), 4);
    Test.assertEqual(f.service.isSaveFailing(), true);
    f.backend.failWrites = false;
    Test.assertEqual(f.service.endSession(), true);
    Test.assertEqual(f.completed().size(), 1);
    return true;
}

(:test)
function testDurationCountsOnlyVisibleRunningTime(logger as Logger) as Boolean {
    var f = new CountingFixture();
    var session = f.service.getSession() as DhikrSession;
    f.clock.advance(10);
    f.service.increment();
    Test.assertEqual(session.durationSec, 10);
    f.service.pause();
    f.clock.advance(100);
    f.service.resume();
    f.clock.advance(5);
    f.service.increment();
    Test.assertEqual(session.durationSec, 15);
    f.service.onViewHidden();
    f.clock.advance(1000);
    f.service.onViewShown();
    f.clock.advance(2);
    f.service.increment();
    Test.assertEqual(session.durationSec, 17);
    return true;
}

(:test)
function testChangingTargetStartsFreshCountAndKeepsHistory(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(100);
    f.incrementTimes(110);
    Test.assertEqual(f.service.setTarget(33), true);
    Test.assertEqual(f.service.getCount(), 0);
    Test.assertEqual(f.service.getTarget(), 33);
    var records = f.completed();
    Test.assertEqual(records.size(), 1);
    Test.assertEqual(records[0]["c"], 110);
    Test.assertEqual(records[0]["tg"], 100);
    Test.assertEqual(records[0]["why"], Constants.END_TARGET_CHANGED);
    Test.assertEqual(f.storedActive() == null, true);
    return true;
}

(:test)
function testChoosingSameTargetKeepsCount(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(33);
    f.incrementTimes(10);
    Test.assertEqual(f.service.setTarget(33), true);
    Test.assertEqual(f.service.getCount(), 10);
    Test.assertEqual(f.completed().size(), 0);
    return true;
}

(:test)
function testTargetChangeFailureKeepsSession(logger as Logger) as Boolean {
    var f = new CountingFixture();
    f.service.setTarget(100);
    f.incrementTimes(12);
    f.backend.failWrites = true;
    Test.assertEqual(f.service.setTarget(33), false);
    Test.assertEqual(f.service.getCount(), 12);
    Test.assertEqual(f.service.getTarget(), 100);
    Test.assertEqual(f.service.isSaveFailing(), true);
    return true;
}
