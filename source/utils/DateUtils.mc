import Toybox.Lang;
import Toybox.Time;
import Toybox.Time.Gregorian;

// Date helpers. A "date key" is the local calendar date as YYYYMMDD and a
// "month key" is YYYYMM; both are plain numbers, cheap to store and compare.
module DateUtils {

    // Short local date for headers, e.g. "Tue 1 Dec". Day and month names come
    // from the watch's own locale via Gregorian.FORMAT_MEDIUM.
    function formatHeaderDate(moment as Moment) as String {
        var info = Gregorian.info(moment, Time.FORMAT_MEDIUM);
        return Lang.format("$1$ $2$ $3$", [info.day_of_week, info.day, info.month]);
    }

    function composeDateKey(year as Number, month as Number, day as Number) as Number {
        return year * 10000 + month * 100 + day;
    }

    function monthKeyOf(dateKey as Number) as Number {
        return dateKey / 100;
    }

    // Plausibility check used when validating stored data.
    function isValidDateKey(dateKey as Number) as Boolean {
        var month = (dateKey / 100) % 100;
        var day = dateKey % 100;
        return dateKey >= 20000101 && dateKey <= 21001231 && month >= 1 && month <= 12 && day >= 1 && day <= 31;
    }
}
