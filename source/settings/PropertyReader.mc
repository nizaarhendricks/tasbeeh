import Toybox.Application;
import Toybox.Lang;

// Reads the app settings a user enters in the Garmin Connect app on their
// phone (resources/settings). Unit tests substitute an in-memory reader.
class PropertyReader {

    function initialize() {
    }

    function getString(key as String) as String? {
        var value = read(key);
        return (value instanceof String) ? value as String : null;
    }

    function getNumber(key as String) as Number? {
        var value = read(key);
        return (value instanceof Number) ? value as Number : null;
    }

    function read(key as String) {
        try {
            return Application.Properties.getValue(key);
        } catch (e) {
            return null;
        }
    }
}
