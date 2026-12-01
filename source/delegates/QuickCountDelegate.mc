import Toybox.Lang;
import Toybox.WatchUi;

// fenix 6 Pro mapping on the counter:
//   START    count (or resume, when paused)
//   UP       undo
//   DOWN     reserved for the statistics shortcut (Phase 6); does nothing yet
//   hold UP  counter menu: pause/resume, target, reset, end session
//   BACK     leave; the session stays saved and can be resumed from Home
class QuickCountDelegate extends WatchUi.BehaviorDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        BehaviorDelegate.initialize();
        _service = service;
    }

    function onSelect() as Boolean {
        if (_service.isPaused()) {
            _service.resume();
        } else {
            _service.increment();
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onPreviousPage() as Boolean {
        _service.undo();
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        return true;
    }

    function onMenu() as Boolean {
        CounterMenus.openMain(_service);
        return true;
    }

    function onBack() as Boolean {
        _service.leaveCounter();
        WatchUi.popView(WatchUi.SLIDE_RIGHT);
        return true;
    }
}
