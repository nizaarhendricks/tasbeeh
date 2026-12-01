import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Shown once a Salah Tasbeeh sequence of 99 has been completed and saved.
class CompletionView extends WatchUi.View {
    private var _dome as BitmapResource;
    private var _title as String;
    private var _durationLabel as String;
    private var _hint as String;
    private var _durationSec as Number;

    function initialize(durationSec as Number) {
        View.initialize();
        _durationSec = durationSec;
        _dome = WatchUi.loadResource(Rez.Drawables.DomeIcon) as BitmapResource;
        _title = Res.str(Rez.Strings.CompleteTitle);
        _durationLabel = Res.str(Rez.Strings.ChipDuration);
        _hint = Res.str(Rez.Strings.CompleteHint);
    }

    function onUpdate(dc as Dc) as Void {
        var m = new LayoutMetrics(dc);
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();

        CounterRenderer.drawRing(dc, m, 1.0, Theme.COLOR_COMPLETE);
        CounterRenderer.drawHeader(dc, m, _dome, _title);
        CounterRenderer.drawCount(dc, m, CounterRenderer.Y_COUNT, Constants.SALAH_TOTAL, CounterRenderer.numberFonts(),
            Theme.COLOR_COMPLETE);
        CounterRenderer.drawGoalCaption(dc, m, Lang.format(_durationLabel, [NumberUtils.formatDuration(_durationSec)]),
            Theme.COLOR_TEXT_SECONDARY);
        CounterRenderer.drawChip(dc, m, _hint, Theme.COLOR_TEXT_MUTED, Theme.COLOR_TEXT_SECONDARY);
    }
}
