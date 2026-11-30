import Toybox.Lang;
import Toybox.WatchUi;

// DEVELOPMENT SCAFFOLDING, paired with ModulePendingView. Removed by Phase 8.
class ModulePendingDelegate extends WatchUi.BehaviorDelegate {

    function initialize() {
        BehaviorDelegate.initialize();
    }

    function onBack() as Boolean {
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
