import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Date helpers. Phase 6 adds local-date keys and week/month boundaries here.
module DateUtils {

    // Short local date for headers, e.g. "Tue 1 Dec". Day and month names come
    // from the watch's own locale via Gregorian.FORMAT_MEDIUM.
    function formatHeaderDate(moment as Moment) as String {
        var info = Gregorian.info(moment, Time.FORMAT_MEDIUM);
        return Lang.format("$1$ $2$ $3$", [info.day_of_week, info.day, info.month]);
    }
}
