import Toybox.Lang;
import Toybox.System;

// Console logging for debug builds only; release builds compile the no-op.
module Log {

    (:debug)
    function info(message as String) as Void {
        System.println("[Tasbeeh] " + message);
    }

    (:release)
    function info(message as String) as Void {
    }
}
