import Toybox.Lang;

// The guided 33 / 33 / 33 Salah Tasbeeh sequence. All stage logic lives here;
// views never decide when a stage changes. Counting, persistence and recovery
// are delegated to CountingService, so Salah sessions behave exactly like
// Quick Count sessions underneath.
//
// The stage is derived from the session position, never stored separately,
// so it cannot fall out of step with the count:
//   position 0..32  -> stage 0 (SubhanAllah)
//   position 33..65 -> stage 1 (Alhamdulillah)
//   position 66..98 -> stage 2 (Allahu Akbar)
//   position 99     -> sequence complete
// Reaching 33 moves straight to the next stage at 0/33; undoing at 0/33
// returns to the previous stage at 32/33.
class SalahTasbeehService {
    private var _counting as CountingService;

    function initialize(counting as CountingService) {
        _counting = counting;
    }

    // ---- Queries ----------------------------------------------------------

    function hasSession() as Boolean {
        var s = _counting.getSession();
        return s != null && s.kind == Constants.SESSION_SALAH;
    }

    function position() as Number {
        return _counting.getCount();
    }

    // 0, 1 or 2.
    function stageIndex() as Number {
        return stageForPosition(position());
    }

    // Count within the current stage, 0..32 (33 only while a completion is
    // waiting to be saved).
    function stageCount() as Number {
        return position() - stageIndex() * Constants.SALAH_STAGE_SIZE;
    }

    function isPaused() as Boolean {
        return _counting.isPaused();
    }

    function isSaveFailing() as Boolean {
        return _counting.isSaveFailing();
    }

    // ---- Actions ----------------------------------------------------------

    function start() as Void {
        _counting.startOrResume(Constants.SESSION_SALAH);
    }

    // Returns a CountResult: OK, STAGE_COMPLETE (at 33 and 66),
    // SESSION_COMPLETE (at 99, record saved), SAVE_FAILED (at 99, not saved;
    // pressing again retries), PAUSED or NO_SESSION.
    function increment() as Number {
        if (!hasSession()) {
            return CountResult.NO_SESSION;
        }
        if (position() >= Constants.SALAH_TOTAL) {
            return completeSequence();
        }
        var result = _counting.incrementPhrase(stageIndex());
        if (result != CountResult.OK && result != CountResult.TARGET_REACHED) {
            return result;
        }
        var p = position();
        if (p >= Constants.SALAH_TOTAL) {
            return completeSequence();
        }
        if (p % Constants.SALAH_STAGE_SIZE == 0) {
            return CountResult.STAGE_COMPLETE;
        }
        return CountResult.OK;
    }

    // Undoes the last press, crossing back into the previous stage if needed.
    function undo() as Number {
        if (!hasSession()) {
            return CountResult.NO_SESSION;
        }
        var p = position();
        if (p == 0) {
            return CountResult.NOTHING_TO_UNDO;
        }
        // The press being undone moved the position from p-1 to p, so it
        // belonged to the stage of p-1.
        return _counting.undoPhrase(stageForPosition(p - 1));
    }

    // Back to 0 in the current stage. Recitations stay counted (D1).
    function restartStage() as Boolean {
        if (!hasSession()) {
            return false;
        }
        var steps = stageCount();
        if (steps == 0) {
            return true;
        }
        return _counting.rewind(steps);
    }

    // Saves the recitations so far and starts again at SubhanAllah 0/33.
    function restartSession() as Boolean {
        if (!hasSession()) {
            return false;
        }
        return _counting.reset();
    }

    // ---- Internals --------------------------------------------------------

    private function completeSequence() as Number {
        return _counting.complete() ? CountResult.SESSION_COMPLETE : CountResult.SAVE_FAILED;
    }

    private function stageForPosition(p as Number) as Number {
        var stage = p / Constants.SALAH_STAGE_SIZE;
        return (stage >= Constants.SALAH_STAGES) ? Constants.SALAH_STAGES - 1 : stage;
    }
}
