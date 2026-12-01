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
        if (dest == DEST_QUICK_COUNT) {
            var service = getApp().getCountingService();
            service.startOrResumeQuick();
            WatchUi.pushView(new QuickCountView(service), new QuickCountDelegate(service), WatchUi.SLIDE_LEFT);
            return;
        }
        WatchUi.pushView(
            new ModulePendingView(titleFor(dest), plannedPhaseFor(dest)),
            new ModulePendingDelegate(),
            WatchUi.SLIDE_LEFT
        );
    }
}
