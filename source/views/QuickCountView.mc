import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Quick Count screen. Layout and drawing are shared with Salah Tasbeeh
// through CounterRenderer; this view only decides what to show.
class QuickCountView extends WatchUi.View {
    private var _service as CountingService;
    private var _metrics as LayoutMetrics? = null;
    private var _dome as BitmapResource;
    private var _title as String;
    private var _libraryTitle as String;
    private var _pausedTitle as String;
    private var _noTarget as String;
    private var _of as String;
    private var _remaining as String;
    private var _reached as String;
    private var _beyond as String;
    private var _notSaved as String;

    function initialize(service as CountingService) {
        View.initialize();
        _service = service;
        _dome = WatchUi.loadResource(Rez.Drawables.DomeIcon) as BitmapResource;
        _title = Res.str(Rez.Strings.MenuQuickCount).toUpper();
        _libraryTitle = Res.str(Rez.Strings.MenuLibrary).toUpper();
        _pausedTitle = Res.str(Rez.Strings.PausedTitle);
        _noTarget = Res.str(Rez.Strings.NoTarget).toUpper();
        _of = Res.str(Rez.Strings.OfLabel);
        _remaining = Res.str(Rez.Strings.ChipRemaining);
        _reached = Res.str(Rez.Strings.ChipReached);
        _beyond = Res.str(Rez.Strings.ChipBeyond);
        _notSaved = Res.str(Rez.Strings.ChipNotSaved);
    }

    private var _arabic as BitmapResource? = null;
    private var _arabicDim as BitmapResource? = null;
    private var _arabicFor as String = "";

    // The Dhikr's Arabic (normal or paused), loaded once per Dhikr.
    private function arabicFor(dhikr as Dhikr, paused as Boolean) as BitmapResource {
        if (!_arabicFor.equals(dhikr.id)) {
            _arabic = WatchUi.loadResource(dhikr.arabicCounter as ResourceId) as BitmapResource;
            _arabicDim = WatchUi.loadResource(dhikr.arabicCounterDim as ResourceId) as BitmapResource;
            _arabicFor = dhikr.id;
        }
        return (paused ? _arabicDim : _arabic) as BitmapResource;
    }

    function onLayout(dc as Dc) as Void {
        _metrics = new LayoutMetrics(dc);
    }

    function onShow() as Void {
        _service.onViewShown();
    }

    function onHide() as Void {
        _service.onViewHidden();
    }

    function onUpdate(dc as Dc) as Void {
        var m = _metrics;
        if (m == null) {
            m = new LayoutMetrics(dc);
            _metrics = m;
        }
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();

        var session = _service.getSession();
        if (session == null) {
            return;
        }
        var paused = session.isPaused();
        var count = session.position;
        var target = session.target;

        var fraction = 0.0;
        var ringColor = Theme.COLOR_EMERALD;
        if (target > 0) {
            fraction = count.toFloat() / target.toFloat();
            if (count >= target) {
                ringColor = Theme.COLOR_COMPLETE;
            }
        }
        CounterRenderer.drawRing(dc, m, fraction, paused ? Theme.COLOR_TEXT_SECONDARY : ringColor);
        var countColor = paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT;
        var dhikr = (session.dhikrId.length() > 0) ? getApp().getLibrary().find(session.dhikrId) : null;
        var withArabic = dhikr != null && dhikr.arabicCounter != null;

        // Header: dome and gold title: "QUICK COUNT" for a free count,
        // "DHIKR LIBRARY" for a built-in Dhikr, a custom Dhikr's own name.
        // A built-in Dhikr shows its Arabic below the title, with the
        // transliteration under it if the user chose that (D12).
        var title = _title;
        if (dhikr != null) {
            title = dhikr.isCustom ? dhikr.name : _libraryTitle;
        }
        CounterRenderer.drawHeader(dc, m, _dome, paused ? _pausedTitle : title);

        var goalY = CounterRenderer.Y_GOAL;
        var chipY = CounterRenderer.Y_CHIP;
        if (withArabic) {
            var withLatin = getApp().getSettings().showsTransliteration();
            CounterRenderer.drawArabic(dc, m, arabicFor(dhikr as Dhikr, paused), withLatin ? (dhikr as Dhikr).name : null);
            CounterRenderer.drawCount(dc, m, CounterRenderer.countYWithArabic(withLatin), count,
                CounterRenderer.numberFontsWithArabic(withLatin), countColor);
            goalY = CounterRenderer.Y_GOAL_WITH_ARABIC;
            chipY = CounterRenderer.Y_CHIP_WITH_ARABIC;
        } else {
            CounterRenderer.drawCount(dc, m, CounterRenderer.Y_COUNT, count, CounterRenderer.numberFonts(), countColor);
        }

        if (target == 0) {
            CounterRenderer.drawGoalCaptionAt(dc, m, _noTarget, Theme.COLOR_TEXT_SECONDARY, goalY);
        } else {
            CounterRenderer.drawGoalAt(dc, m, _of, target, paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT, goalY);
        }

        if (_service.isSaveFailing()) {
            CounterRenderer.drawChipAt(dc, m, _notSaved, Theme.COLOR_ERROR, Theme.COLOR_ERROR, chipY);
        } else if (target > 0) {
            var outline = paused ? Theme.COLOR_TEXT_MUTED : Theme.COLOR_EMERALD;
            var textColor = paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT;
            var doneColor = paused ? outline : Theme.COLOR_COMPLETE;
            if (count < target) {
                CounterRenderer.drawChipAt(dc, m, Lang.format(_remaining, [NumberUtils.formatThousands(target - count)]), outline, textColor, chipY);
            } else if (count == target) {
                CounterRenderer.drawChipAt(dc, m, _reached, doneColor, paused ? textColor : Theme.COLOR_COMPLETE, chipY);
            } else {
                CounterRenderer.drawChipAt(dc, m, Lang.format(_beyond, [NumberUtils.formatThousands(count - target)]), doneColor, textColor, chipY);
            }
        }
    }
}
