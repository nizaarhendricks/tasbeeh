import Toybox.Lang;
import Toybox.WatchUi;

// Counter menu (hold UP).
class CounterMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        Menu2InputDelegate.initialize();
        _service = service;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :pause) {
            _service.togglePause();
            WatchUi.popView(WatchUi.SLIDE_DOWN);
        } else if (id == :target) {
            WatchUi.switchToView(CounterMenus.buildTargetMenu(_service), new TargetMenuDelegate(_service), WatchUi.SLIDE_LEFT);
        } else if (id == :reset) {
            WatchUi.switchToView(new WatchUi.Confirmation(Res.str(Rez.Strings.ConfirmReset)),
                new ResetConfirmDelegate(_service), WatchUi.SLIDE_IMMEDIATE);
        } else if (id == :end) {
            WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
            // If saving fails the session stays open and the counter shows "Not saved".
            if (_service.endSession()) {
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
            }
        }
    }
}

// Target choice: presets or custom.
class TargetMenuDelegate extends WatchUi.Menu2InputDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        Menu2InputDelegate.initialize();
        _service = service;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        if (id == :custom) {
            var current = _service.getTarget();
            var editor = new TargetEditor(current > 0 ? current : 100);
            var view = new CustomTargetView(editor);
            WatchUi.switchToView(view, new CustomTargetDelegate(_service, editor, view), WatchUi.SLIDE_LEFT);
        } else if (id instanceof Number) {
            _service.setTarget(id as Number);
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
        }
    }
}

// Reset confirmation. The Confirmation view closes itself after a response.
class ResetConfirmDelegate extends WatchUi.ConfirmationDelegate {
    private var _service as CountingService;

    function initialize(service as CountingService) {
        ConfirmationDelegate.initialize();
        _service = service;
    }

    function onResponse(response as Confirm) as Boolean {
        if (response == WatchUi.CONFIRM_YES) {
            _service.reset();
        }
        return true;
    }
}

// Custom target editor: UP/DOWN change the digit, START moves right and
// confirms on the last digit, BACK moves left and cancels on the first.
class CustomTargetDelegate extends WatchUi.BehaviorDelegate {
    private var _service as CountingService;
    private var _editor as TargetEditor;
    private var _view as CustomTargetView;

    function initialize(service as CountingService, editor as TargetEditor, view as CustomTargetView) {
        BehaviorDelegate.initialize();
        _service = service;
        _editor = editor;
        _view = view;
    }

    function onPreviousPage() as Boolean {
        _editor.increase();
        _view.setInvalid(false);
        WatchUi.requestUpdate();
        return true;
    }

    function onNextPage() as Boolean {
        _editor.decrease();
        _view.setInvalid(false);
        WatchUi.requestUpdate();
        return true;
    }

    function onSelect() as Boolean {
        if (_editor.advance()) {
            if (_editor.isValid()) {
                _service.setTarget(_editor.value());
                WatchUi.popView(WatchUi.SLIDE_RIGHT);
                return true;
            }
            _view.setInvalid(true);
        }
        WatchUi.requestUpdate();
        return true;
    }

    function onBack() as Boolean {
        if (!_editor.back()) {
            WatchUi.popView(WatchUi.SLIDE_RIGHT);
            return true;
        }
        _view.setInvalid(false);
        WatchUi.requestUpdate();
        return true;
    }
}
