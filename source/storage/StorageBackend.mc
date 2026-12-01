import Toybox.Application;
import Toybox.Lang;

// Thin wrapper over Application.Storage that turns exceptions (for example a
// full object store) into a false return value. Unit tests substitute an
// in-memory subclass so they never touch the simulator's real storage.
class StorageBackend {

    function initialize() {
    }

    // Returns the stored value, or null if the key does not exist.
    function getValue(key as String) {
        return Application.Storage.getValue(key);
    }

    function setValue(key as String, value) as Boolean {
        try {
            Application.Storage.setValue(key, value as Application.PropertyValueType);
            return true;
        } catch (e) {
            Log.info("Storage write failed for " + key);
            return false;
        }
    }

    function deleteValue(key as String) as Boolean {
        try {
            Application.Storage.deleteValue(key);
            return true;
        } catch (e) {
            Log.info("Storage delete failed for " + key);
            return false;
        }
    }
}
