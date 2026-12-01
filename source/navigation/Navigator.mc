import Toybox.Lang;
import Toybox.WatchUi;

// Central navigation. Delegates ask the Navigator to open a destination
// rather than constructing views themselves, so screens can be replaced
// phase by phase without touching the delegates that lead to them.
module Navigator {
    const DEST_QUICK_COUNT = 0;
    const DEST_SALAH       = 1;
    const DEST_LIBRARY     = 2;
    const DEST_STATISTICS  = 3;
    const DEST_GOALS       = 4;
    const DEST_HISTORY     = 5;
    const DEST_SETTINGS    = 6;
    const DEST_CONTINUE    = 7;   // shown on Home only while a session is open (D13)

    // Order of entries on the Home screen. Counting comes first so the user
    // can start within two interactions of launching the app.
    function homeDestinations() as Array<Number> {
        return [
            DEST_QUICK_COUNT,
            DEST_SALAH,
            DEST_LIBRARY,
            DEST_STATISTICS,
            DEST_GOALS,
            DEST_HISTORY,
            DEST_SETTINGS
        ] as Array<Number>;
    }

    function titleFor(dest as Number) as String {
        var ids = [
            Rez.Strings.MenuQuickCount,
            Rez.Strings.MenuSalah,
            Rez.Strings.MenuLibrary,
            Rez.Strings.MenuStatistics,
            Rez.Strings.MenuGoals,
            Rez.Strings.MenuHistory,
            Rez.Strings.MenuSettings
        ];
        return WatchUi.loadResource(ids[dest]) as String;
    }

    // Development phase in which each module is delivered (see DEVELOPMENT_PLAN.md).
    function plannedPhaseFor(dest as Number) as Number {
        var phases = [2, 3, 5, 6, 7, 6, 4] as Array<Number>;
        return phases[dest];
    }

    function open(dest as Number) as Void {
        if (dest == DEST_CONTINUE) {
            openContinue();
            return;
        }
        if (dest == DEST_QUICK_COUNT) {
            openCounter(Constants.SESSION_QUICK, false);
            return;
        }
        if (dest == DEST_SALAH) {
            openCounter(Constants.SESSION_SALAH, false);
            return;
        }
        if (dest == DEST_SETTINGS) {
            SettingsMenus.open();
            return;
        }
        if (dest == DEST_LIBRARY) {
            var view = new LibraryView(getApp().getLibrary());
            WatchUi.pushView(view, new LibraryDelegate(view), WatchUi.SLIDE_LEFT);
            return;
        }
        WatchUi.pushView(
            new ModulePendingView(titleFor(dest), plannedPhaseFor(dest)),
            new ModulePendingDelegate(),
            WatchUi.SLIDE_LEFT
        );
    }

    // Opens Quick Count (resuming any Quick Count session) or Salah Tasbeeh.
    function openCounter(kind as Number, replace as Boolean) as Void {
        openRequest(kind, null, replace);
    }

    // Opens Quick Count for a library Dhikr, with that Dhikr's target.
    function openDhikr(dhikrId as String, replace as Boolean) as Void {
        openRequest(Constants.SESSION_QUICK, dhikrId, replace);
    }

    // If a different session has counts, asks first (D3); an empty one is
    // simply dropped. `replace` swaps out the current screen (used from menus
    // and the completion screen) instead of stacking a new one.
    function openRequest(kind as Number, dhikrId as String?, replace as Boolean) as Void {
        var app = getApp();
        var counting = app.getCountingService();
        var active = counting.getSession();
        if (active != null && counting.differsFrom(kind, dhikrId)) {
            if (active.count > 0) {
                if (replace) {
                    WatchUi.popView(WatchUi.SLIDE_IMMEDIATE);
                }
                CounterMenus.openConflict(counting, active, kind, dhikrId);
                return;
            }
            counting.discardIfEmpty();
        }
        if (dhikrId != null) {
            counting.startQuickWith(dhikrId, app.getLibrary().targetFor(dhikrId));
        } else {
            counting.startOrResume(kind);
        }

        if (kind == Constants.SESSION_SALAH) {
            var salah = app.getSalahService();
            var salahView = new SalahTasbeehView(salah, counting);
            var salahDelegate = new SalahTasbeehDelegate(salah, counting);
            if (replace) {
                WatchUi.switchToView(salahView, salahDelegate, WatchUi.SLIDE_LEFT);
            } else {
                WatchUi.pushView(salahView, salahDelegate, WatchUi.SLIDE_LEFT);
            }
        } else {
            var quickView = new QuickCountView(counting);
            var quickDelegate = new QuickCountDelegate(counting);
            if (replace) {
                WatchUi.switchToView(quickView, quickDelegate, WatchUi.SLIDE_LEFT);
            } else {
                WatchUi.pushView(quickView, quickDelegate, WatchUi.SLIDE_LEFT);
            }
        }
    }

    // Resumes the open session exactly where it was.
    function openContinue() as Void {
        var session = getApp().getCountingService().getSession();
        if (session == null) {
            return;
        }
        if (session.kind == Constants.SESSION_QUICK && session.dhikrId.length() > 0) {
            openDhikr(session.dhikrId, false);
        } else {
            openCounter(session.kind, false);
        }
    }

    // Replaces the Salah screen with the completion screen.
    function showCompletion(durationSec as Number) as Void {
        WatchUi.switchToView(new CompletionView(durationSec), new CompletionDelegate(), WatchUi.SLIDE_UP);
    }
}
