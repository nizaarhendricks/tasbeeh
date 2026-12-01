import Toybox.Lang;
import Toybox.WatchUi;

// Resource loading shorthand.
module Res {
    function str(id as ResourceId) as String {
        return WatchUi.loadResource(id) as String;
    }
}
