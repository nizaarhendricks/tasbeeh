import Toybox.Lang;

// Vibration events. One per meaning, so each can have its own rhythm.
module HapticEvent {
    const COUNT = 0;            // every accepted count
    const MILESTONE = 1;        // every N counts (setting)
    const STAGE_COMPLETE = 2;   // Salah: 33 and 66
    const TARGET_REACHED = 3;   // Quick Count: target reached
    const SESSION_COMPLETE = 4; // Salah: 99
    const UNDO = 5;             // a count was undone
    const ERROR = 6;            // press had no effect (paused, nothing to undo, limit, not saved)
    const RESUMED = 7;          // counting resumed after pause
    const COUNT_OF_EVENTS = 8;
}

// Vibration profiles (setting).
module HapticProfile {
    const SILENT = 0;    // no vibration
    const SUBTLE = 1;    // completions only
    const BALANCED = 2;  // every count, completions, undo and errors
    const FULL = 3;      // everything, including milestones
    const DEFAULT = FULL;
}

// Pure decisions about vibration, with no hardware calls, so all of it is
// unit-tested. HapticManager applies these decisions on the watch.
module HapticPolicy {

    // Patterns are [dutyCycle 0..100, milliseconds] steps; duty 0 is a pause.
    // They differ by rhythm (number and spacing of pulses), not only by
    // strength, because some Garmin hardware ignores the duty cycle.
    // Connect IQ plays at most 8 steps per vibration.
    function patternFor(event as Number) as Array<Array<Number>> {
        if (event == HapticEvent.COUNT) {
            return [[50, 40]] as Array<Array<Number>>;                                   // tick
        } else if (event == HapticEvent.MILESTONE) {
            return [[80, 60], [0, 90], [80, 60]] as Array<Array<Number>>;                // tick-tick
        } else if (event == HapticEvent.STAGE_COMPLETE || event == HapticEvent.TARGET_REACHED) {
            return [[100, 350]] as Array<Array<Number>>;                                 // one long pulse
        } else if (event == HapticEvent.SESSION_COMPLETE) {
            return [[100, 400], [0, 150], [100, 150], [0, 150], [100, 400]] as Array<Array<Number>>; // long-short-long
        } else if (event == HapticEvent.UNDO) {
            return [[30, 30], [0, 70], [30, 30]] as Array<Array<Number>>;                // two faint ticks
        } else if (event == HapticEvent.ERROR) {
            return [[100, 30], [0, 40], [100, 30], [0, 40], [100, 30]] as Array<Array<Number>>; // fast triple buzz
        }
        return [[60, 80]] as Array<Array<Number>>;                                       // RESUMED: soft pulse
    }

    function totalDurationMs(pattern as Array<Array<Number>>) as Number {
        var total = 0;
        for (var i = 0; i < pattern.size(); i++) {
            total += pattern[i][1];
        }
        return total;
    }

    // Higher wins: a lower-priority vibration never cuts off a higher one
    // that is still playing.
    function priorityOf(event as Number) as Number {
        if (event == HapticEvent.SESSION_COMPLETE) {
            return 4;
        } else if (event == HapticEvent.STAGE_COMPLETE || event == HapticEvent.TARGET_REACHED) {
            return 3;
        } else if (event == HapticEvent.MILESTONE) {
            return 2;
        } else if (event == HapticEvent.ERROR || event == HapticEvent.UNDO || event == HapticEvent.RESUMED) {
            return 1;
        }
        return 0;
    }

    function isEnabled(event as Number, profile as Number) as Boolean {
        if (profile == HapticProfile.SILENT) {
            return false;
        }
        var completion = event == HapticEvent.STAGE_COMPLETE || event == HapticEvent.TARGET_REACHED
            || event == HapticEvent.SESSION_COMPLETE;
        if (profile == HapticProfile.SUBTLE) {
            return completion;
        }
        if (profile == HapticProfile.BALANCED) {
            return event != HapticEvent.MILESTONE && event != HapticEvent.RESUMED;
        }
        return true;
    }

    // Which vibration a count press deserves. `shown` is the number on screen
    // after the press (Salah: the count within the stage).
    function eventForCount(result as Number, shown as Number, milestoneInterval as Number) as Number {
        if (result == CountResult.SESSION_COMPLETE) {
            return HapticEvent.SESSION_COMPLETE;
        } else if (result == CountResult.STAGE_COMPLETE) {
            return HapticEvent.STAGE_COMPLETE;
        } else if (result == CountResult.TARGET_REACHED) {
            return HapticEvent.TARGET_REACHED;
        } else if (result == CountResult.OK) {
            if (milestoneInterval > 0 && shown > 0 && shown % milestoneInterval == 0) {
                return HapticEvent.MILESTONE;
            }
            return HapticEvent.COUNT;
        }
        // PAUSED, LIMIT, NO_SESSION, SAVE_FAILED: the press did not count.
        return HapticEvent.ERROR;
    }

    function eventForUndo(result as Number) as Number {
        return (result == CountResult.OK) ? HapticEvent.UNDO : HapticEvent.ERROR;
    }

    // Whether to play now, given what may still be playing.
    function shouldPlay(event as Number, profile as Number, systemVibrationOn as Boolean,
            nowMs as Number, busyUntilMs as Number, busyPriority as Number) as Boolean {
        if (!systemVibrationOn || !isEnabled(event, profile)) {
            return false;
        }
        if (nowMs < busyUntilMs && priorityOf(event) < busyPriority) {
            return false;
        }
        return true;
    }
}
