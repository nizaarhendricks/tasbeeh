import Toybox.Lang;
import Toybox.Math;

// Outcome of a count operation. Phase 4 maps these to haptic feedback.
module CountResult {
    const OK = 0;
    const TARGET_REACHED = 1;
    const PAUSED = 2;
    const LIMIT = 3;
    const NOTHING_TO_UNDO = 4;
    const NO_SESSION = 5;
    const STAGE_COMPLETE = 6;
    const SESSION_COMPLETE = 7;
    const SAVE_FAILED = 8;
}

// Owns the single active session (decision D3), Quick Count or Salah Tasbeeh.
// Every count change goes through here; views only read state and call
// these methods. Salah sequence rules live in SalahTasbeehService, which
// drives this service with phrase-aware calls.
//
// Durability (D5): the active session is written to storage on every accepted
// count, so a crash cannot lose one. The active key exists only while the
// session has counts. Completing a session appends a record and then clears
// the active key; if the app dies between those two writes, recovery sees the
// record and does not finalise the session again.
//
// Statistics rule (D1): undo removes a count; reset, end and changing the
// target keep everything recited so far as a completed record.
// Changing the target starts a fresh count (D7).
class CountingService {
    private var _store as StorageManager;
    private var _clock as Clock;
    private var _session as DhikrSession? = null;
    private var _activeSince as Number? = null;
    private var _visible as Boolean = false;
    private var _saveFailed as Boolean = false;
    private var _lastCompletedDuration as Number = 0;

    function initialize(store as StorageManager, clock as Clock, recovered as DhikrSession?) {
        _store = store;
        _clock = clock;
        _session = recovered;
    }

    // ---- Queries ----------------------------------------------------------

    function getSession() as DhikrSession? {
        return _session;
    }

    function hasResumableSession() as Boolean {
        var s = _session;
        return s != null && s.count > 0;
    }

    // Position in the count (what the counter shows).
    function getCount() as Number {
        var s = _session;
        return (s == null) ? 0 : s.position;
    }

    // Recitations in the session (what statistics use).
    function getRecited() as Number {
        var s = _session;
        return (s == null) ? 0 : s.count;
    }

    // Seconds of the most recently completed session, for the completion screen.
    function getLastCompletedDuration() as Number {
        return _lastCompletedDuration;
    }

    function getTarget() as Number {
        var s = _session;
        return (s == null) ? 0 : s.target;
    }

    function getRemaining() as Number {
        var s = _session;
        if (s == null || s.target == 0 || s.position >= s.target) {
            return 0;
        }
        return s.target - s.position;
    }

    function getProgress() as Float {
        var s = _session;
        if (s == null || s.target == 0) {
            return 0.0;
        }
        return s.position.toFloat() / s.target.toFloat();
    }

    function isPaused() as Boolean {
        var s = _session;
        return s != null && s.isPaused();
    }

    // True while the latest save has failed; the UI must say so.
    function isSaveFailing() as Boolean {
        return _saveFailed;
    }

    // ---- Session lifecycle ------------------------------------------------

    // Opens a counter of the given kind: resumes the active session if it is
    // that kind, or starts a new one in memory (stored once it has a count).
    // Callers resolve a different-kind session first (see Navigator, D3).
    function startOrResume(kind as Number) as Void {
        if (_session != null) {
            return;
        }
        var now = _clock.nowSeconds();
        _session = newSession(kind, (kind == Constants.SESSION_SALAH) ? Constants.SALAH_DHIKR_ID : "",
            (kind == Constants.SESSION_SALAH) ? Constants.SALAH_TOTAL : 0, now);
    }

    function startOrResumeQuick() as Void {
        startOrResume(Constants.SESSION_QUICK);
    }

    // Starts Quick Count for a library Dhikr with the given target, unless a
    // session is already open (callers resolve that first, see Navigator).
    function startQuickWith(dhikrId as String, target as Number) as Void {
        if (_session != null) {
            return;
        }
        var now = _clock.nowSeconds();
        _session = newSession(Constants.SESSION_QUICK, dhikrId, target, now);
    }

    // True if the open session is not the one being asked for: a different
    // kind, or (when `dhikrId` is given) a different Dhikr.
    function differsFrom(kind as Number, dhikrId as String?) as Boolean {
        var s = _session;
        if (s == null) {
            return false;
        }
        if (s.kind != kind) {
            return true;
        }
        return dhikrId != null && !s.dhikrId.equals(dhikrId);
    }

    // Drops an active session that has no recitations (nothing to keep).
    function discardIfEmpty() as Void {
        var s = _session;
        if (s != null && s.count == 0) {
            _session = null;
            _activeSince = null;
            _saveFailed = !_store.clearActive();
        }
    }

    function onViewShown() as Void {
        _visible = true;
        var s = _session;
        if (s != null && !s.isPaused()) {
            _activeSince = _clock.nowSeconds();
        }
    }

    function onViewHidden() as Void {
        foldTime(_clock.nowSeconds());
        _activeSince = null;
        _visible = false;
        persist();
    }

    // Called when the user leaves the counter with BACK. A session with no
    // counts is discarded; otherwise it stays active for resuming.
    function leaveCounter() as Void {
        var s = _session;
        if (s != null && s.count == 0) {
            _session = null;
            _activeSince = null;
            _saveFailed = !_store.clearActive();
        }
    }

    function onAppStop() as Void {
        foldTime(_clock.nowSeconds());
        _activeSince = null;
        var s = _session;
        if (s != null && s.count == 0) {
            _session = null;
        }
        persist();
    }

    // ---- Counting ---------------------------------------------------------

    function increment() as Number {
        return incrementPhrase(-1);
    }

    // `phrase` is the Salah phrase index of this press, or -1 for none.
    function incrementPhrase(phrase as Number) as Number {
        var s = _session;
        if (s == null) {
            return CountResult.NO_SESSION;
        }
        if (s.isPaused()) {
            return CountResult.PAUSED;
        }
        if (s.count >= Constants.MAX_COUNT || s.position >= Constants.MAX_COUNT) {
            return CountResult.LIMIT;
        }
        var now = _clock.nowSeconds();
        foldTime(now);
        s.addCount(_clock.dateKeyFor(now), phrase);
        s.updatedSec = now;
        persist();
        if (s.target > 0 && s.position == s.target) {
            return CountResult.TARGET_REACHED;
        }
        return CountResult.OK;
    }

    function undo() as Number {
        return undoPhrase(-1);
    }

    // `phrase` is the Salah phrase index of the press being undone, or -1.
    function undoPhrase(phrase as Number) as Number {
        var s = _session;
        if (s == null) {
            return CountResult.NO_SESSION;
        }
        if (s.isPaused()) {
            return CountResult.PAUSED;
        }
        if (!s.removeCount(phrase)) {
            return CountResult.NOTHING_TO_UNDO;
        }
        var now = _clock.nowSeconds();
        foldTime(now);
        s.updatedSec = now;
        persist();
        return CountResult.OK;
    }

    function pause() as Void {
        var s = _session;
        if (s == null || s.isPaused()) {
            return;
        }
        var now = _clock.nowSeconds();
        foldTime(now);
        _activeSince = null;
        s.status = Constants.STATUS_PAUSED;
        s.updatedSec = now;
        persist();
    }

    function resume() as Void {
        var s = _session;
        if (s == null || !s.isPaused()) {
            return;
        }
        var now = _clock.nowSeconds();
        s.status = Constants.STATUS_RUNNING;
        s.updatedSec = now;
        _activeSince = _visible ? now : null;
        persist();
    }

    function togglePause() as Void {
        if (isPaused()) {
            resume();
        } else {
            pause();
        }
    }

    // Moves the position back by `steps` without removing recitations
    // (Salah "restart stage", D1).
    function rewind(steps as Number) as Boolean {
        var s = _session;
        if (s == null || steps <= 0) {
            return false;
        }
        s.rewind(steps);
        s.updatedSec = _clock.nowSeconds();
        persist();
        return true;
    }

    // Saves the session as completed (Salah Tasbeeh at 99) and closes it.
    // Returns false if saving failed; the session then stays open so the
    // completion can be retried and nothing is lost.
    function complete() as Boolean {
        var s = _session;
        if (s == null) {
            return false;
        }
        if (!finalize(Constants.END_COMPLETED)) {
            return false;
        }
        _lastCompletedDuration = s.durationSec;
        _session = null;
        _activeSince = null;
        return true;
    }

    // Sets a new target (0 = none) and starts a fresh count (D7). Counts so
    // far are saved as a completed record first. Choosing the current target
    // again changes nothing. Returns false for values outside 0..MAX_TARGET,
    // or if saving the previous counts failed (the session is then unchanged).
    function setTarget(newTarget as Number) as Boolean {
        var s = _session;
        if (s == null || s.kind != Constants.SESSION_QUICK || newTarget < 0 || newTarget > Constants.MAX_TARGET) {
            return false;
        }
        if (newTarget == s.target) {
            return true;
        }
        if (s.count == 0) {
            s.target = newTarget;
            s.updatedSec = _clock.nowSeconds();
            persist();
            return true;
        }
        return restartWith(newTarget, Constants.END_TARGET_CHANGED);
    }

    // Saves the counts so far as a completed record and starts a fresh
    // session with the same Dhikr and target. Returns false if saving failed,
    // in which case the current session is kept unchanged.
    function reset() as Boolean {
        var s = _session;
        if (s == null) {
            return false;
        }
        if (s.count == 0) {
            return true;
        }
        return restartWith(s.target, Constants.END_RESET);
    }

    // Saves the session as a completed record and closes it. Returns false if
    // saving failed, in which case the session stays active.
    function endSession() as Boolean {
        var s = _session;
        if (s == null) {
            return true;
        }
        if (s.count > 0 && !finalize(Constants.END_ENDED)) {
            return false;
        }
        if (s.count == 0) {
            _store.clearActive();
        }
        _session = null;
        _activeSince = null;
        return true;
    }

    // ---- Internals --------------------------------------------------------

    // Saves the current session as a completed record, then opens a fresh one
    // with the same kind and Dhikr and the given target.
    private function restartWith(target as Number, reason as Number) as Boolean {
        var s = _session as DhikrSession;
        if (!finalize(reason)) {
            return false;
        }
        var now = _clock.nowSeconds();
        _session = newSession(s.kind, s.dhikrId, target, now);
        _activeSince = _visible ? now : null;
        return true;
    }

    private function newSession(kind as Number, dhikrId as String, target as Number, now as Number) as DhikrSession {
        return new DhikrSession(newId(now), kind, dhikrId, target, now);
    }

    private function finalize(reason as Number) as Boolean {
        var s = _session as DhikrSession;
        var now = _clock.nowSeconds();
        foldTime(now);
        // Stamp the active value with the finalise time first, so if the app
        // stops after the record is written, recovery looks in the record's month.
        s.updatedSec = now;
        if (!_store.saveActive(s.toDict())) {
            _saveFailed = true;
            return false;
        }
        if (!_store.appendCompleted(s.toRecord(now, reason), _clock.monthKeyFor(now))) {
            _saveFailed = true;
            return false;
        }
        // If this delete fails, recovery finds the record by id and discards
        // the stale active value, so the session is never counted twice.
        _store.clearActive();
        _saveFailed = false;
        return true;
    }

    private function persist() as Void {
        var s = _session;
        if (s == null) {
            return;
        }
        if (s.count > 0) {
            _saveFailed = !_store.saveActive(s.toDict());
        } else {
            _saveFailed = !_store.clearActive();
        }
    }

    // Adds time spent visible and running to the session duration.
    private function foldTime(now as Number) as Void {
        var since = _activeSince;
        var s = _session;
        if (since == null || s == null) {
            return;
        }
        if (now > since) {
            s.durationSec += now - since;
        }
        _activeSince = now;
    }

    private function newId(now as Number) as String {
        return now.toString() + "-" + (Math.rand() % 100000).abs().toString();
    }
}
