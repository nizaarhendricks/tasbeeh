import Toybox.Lang;
import Toybox.WatchUi;

// Shown when opening one counter while a session of the other kind has
// counts (decision D3): resume that session, or save it and start the new one.
class SessionConflictDelegate extends WatchUi.Menu2InputDelegate {
    private var _counting as CountingService;
    private var _wantedKind as Number;
    private var _wantedDhikrId as String?;

    function initialize(counting as CountingService, wantedKind as Number, wantedDhikrId as String?) {
        Menu2InputDelegate.initialize();
        _counting = counting;
        _wantedKind = wantedKind;
        _wantedDhikrId = wantedDhikrId;
    }

    function onSelect(item as MenuItem) as Void {
        var id = item.getId();
        var session = _counting.getSession();
        if (id == :resume && session != null) {
            Navigator.openCounter(session.kind, true);
        } else if (id == :startNew) {
            if (_counting.endSession()) {
                Navigator.openRequest(_wantedKind, _wantedDhikrId, true);
            } else {
                // Could not save the open session: keep it and show it, so
                // the "NOT SAVED" warning is visible and nothing is lost.
                if (session != null) {
                    Navigator.openCounter(session.kind, true);
                }
            }
        }
    }
}
