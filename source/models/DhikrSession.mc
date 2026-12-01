import Toybox.Lang;

// One counting session.
//
//  count     recitations: every accepted press not undone. Kept in per-day
//            buckets keyed by local date (D2); always the sum of `days`.
//            This is what statistics use.
//  position  where the user is in the count or sequence. Equal to `count` for
//            Quick Count. For Salah Tasbeeh, "restart stage" moves the position
//            back while the recitations stay counted (D1).
//  phrases   recitations per phrase for Salah Tasbeeh [SubhanAllah,
//            Alhamdulillah, Allahu Akbar]; empty for Quick Count.
class DhikrSession {
    var id as String;
    var kind as Number;
    var dhikrId as String;
    var target as Number;
    var count as Number = 0;
    var position as Number = 0;
    var phrases as Array<Number>;
    var status as Number = Constants.STATUS_RUNNING;
    var startSec as Number;
    var updatedSec as Number;
    var durationSec as Number = 0;
    var days as Dictionary<Number, Number>;

    function initialize(newId as String, newKind as Number, newDhikrId as String, newTarget as Number, startedAt as Number) {
        id = newId;
        kind = newKind;
        dhikrId = newDhikrId;
        target = newTarget;
        startSec = startedAt;
        updatedSec = startedAt;
        days = {} as Dictionary<Number, Number>;
        phrases = (newKind == Constants.SESSION_SALAH) ? [0, 0, 0] as Array<Number> : [] as Array<Number>;
    }

    function isPaused() as Boolean {
        return status == Constants.STATUS_PAUSED;
    }

    // One accepted press. `phrase` is the Salah phrase index, or -1 for none.
    function addCount(dateKey as Number, phrase as Number) as Void {
        var current = days[dateKey];
        days[dateKey] = (current == null) ? 1 : (current as Number) + 1;
        count += 1;
        position += 1;
        if (phrase >= 0 && phrase < phrases.size()) {
            phrases[phrase] += 1;
        }
    }

    // Undoes one press: steps the position back and removes one recitation
    // from the most recent day. `phrase` is the phrase that press belonged to.
    function removeCount(phrase as Number) as Boolean {
        var latest = latestDayWithCounts();
        if (position <= 0 || count <= 0 || latest == null) {
            return false;
        }
        position -= 1;
        if (phrase >= 0 && phrase < phrases.size() && phrases[phrase] > 0) {
            phrases[phrase] -= 1;
        }
        var remaining = (days[latest] as Number) - 1;
        if (remaining > 0) {
            days[latest] = remaining;
        } else {
            days.remove(latest);
        }
        count -= 1;
        return true;
    }

    // Moves the position back without removing recitations (restart stage).
    function rewind(steps as Number) as Void {
        position = NumberUtils.maxOf(0, position - steps);
    }

    function latestDayWithCounts() as Number? {
        // Date keys are always positive, so -1 means "no day found".
        var keys = days.keys();
        var latest = -1;
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i];
            if (key > latest) {
                latest = key;
            }
        }
        return (latest < 0) ? null : latest;
    }

    // Compact storage form. Short keys keep records small (see DATA_MODEL.md).
    function toDict() as Dictionary {
        return {
            "id" => id,
            "ki" => kind,
            "dh" => dhikrId,
            "tg" => target,
            "c"  => count,
            "po" => position,
            "ph" => phrases,
            "st" => status,
            "ss" => startSec,
            "us" => updatedSec,
            "du" => durationSec,
            "dy" => days
        };
    }

    // A completed-session record: the session plus when and why it closed.
    function toRecord(endSec as Number, reason as Number) as Dictionary {
        var record = toDict();
        record["en"] = endSec;
        record["why"] = reason;
        return record;
    }
}

// Rebuilds sessions from storage, validating every field. Returns null for
// anything malformed so callers can quarantine it rather than trust it.
module DhikrSessionCodec {

    function decode(raw) as DhikrSession? {
        if (!(raw instanceof Dictionary)) {
            return null;
        }
        var d = raw as Dictionary;
        var id = d["id"];
        var kind = d["ki"];
        var dhikrId = d["dh"];
        var target = d["tg"];
        var status = d["st"];
        var startSec = d["ss"];
        var updatedSec = d["us"];
        var durationSec = d["du"];
        var rawDays = d["dy"];
        var rawPosition = d["po"];
        var rawPhrases = d["ph"];

        if (!(id instanceof String) || (id as String).length() == 0) {
            return null;
        }
        if (!isNumberIn(kind, Constants.SESSION_QUICK, Constants.SESSION_SALAH)) {
            return null;
        }
        if (!(dhikrId instanceof String)) {
            return null;
        }
        if (!isNumberIn(target, 0, Constants.MAX_TARGET)
                || !isNumberIn(status, Constants.STATUS_RUNNING, Constants.STATUS_PAUSED)
                || !isNumberIn(startSec, 0, 2147483647)
                || !isNumberIn(updatedSec, 0, 2147483647)
                || !isNumberIn(durationSec, 0, 2147483647)) {
            return null;
        }
        if (!(rawDays instanceof Dictionary)) {
            return null;
        }

        var days = {} as Dictionary<Number, Number>;
        var sum = 0;
        var keys = (rawDays as Dictionary).keys();
        for (var i = 0; i < keys.size(); i++) {
            var key = keys[i];
            var value = (rawDays as Dictionary)[key];
            if (!(key instanceof Number) || !DateUtils.isValidDateKey(key as Number)
                    || !isNumberIn(value, 1, Constants.MAX_COUNT)) {
                return null;
            }
            days[key as Number] = value as Number;
            sum += value as Number;
        }
        if (sum > Constants.MAX_COUNT) {
            return null;
        }

        var session = new DhikrSession(id as String, kind as Number, dhikrId as String, target as Number, startSec as Number);
        // The day buckets are authoritative; the stored total is derived from them.
        session.count = sum;

        if (kind == Constants.SESSION_SALAH) {
            // Salah: position within 0..99 and no more than the recitations;
            // phrase tallies must account for every recitation.
            if (!isNumberIn(rawPosition, 0, Constants.SALAH_TOTAL) || (rawPosition as Number) > sum) {
                return null;
            }
            if (!(rawPhrases instanceof Array) || (rawPhrases as Array).size() != Constants.SALAH_STAGES) {
                return null;
            }
            var phraseSum = 0;
            for (var p = 0; p < Constants.SALAH_STAGES; p++) {
                var value = (rawPhrases as Array)[p];
                if (!isNumberIn(value, 0, Constants.MAX_COUNT)) {
                    return null;
                }
                session.phrases[p] = value as Number;
                phraseSum += value as Number;
            }
            if (phraseSum != sum) {
                return null;
            }
            session.position = rawPosition as Number;
        } else {
            // Quick Count: position always equals recitations. Sessions saved
            // by 0.2.0 have no "po"/"ph" fields; this derives them.
            session.position = sum;
        }
        session.status = status as Number;
        session.updatedSec = updatedSec as Number;
        session.durationSec = durationSec as Number;
        session.days = days;
        return session;
    }

    function isNumberIn(value, low as Number, high as Number) as Boolean {
        return (value instanceof Number) && (value as Number) >= low && (value as Number) <= high;
    }
}
