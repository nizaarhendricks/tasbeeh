import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Salah Tasbeeh screen: the current phrase in the pill, the count within
// the stage, "of 33", a status chip, and one dot per stage. A completed
// stage is shown by the pill changing phrase and its dot filling in (D9). The ring shows
// progress through the current stage. All stage decisions come from
// SalahTasbeehService.
class SalahTasbeehView extends WatchUi.View {
    private var _salah as SalahTasbeehService;
    private var _counting as CountingService;
    private var _metrics as LayoutMetrics? = null;
    private var _dome as BitmapResource;
    private var _title as String;
    private var _pausedTitle as String;
    private var _of as String;
    private var _remaining as String;
    private var _notSaved as String;
    private var _phrases as Array<String>;

    function initialize(salah as SalahTasbeehService, counting as CountingService) {
        View.initialize();
        _salah = salah;
        _counting = counting;
        _dome = WatchUi.loadResource(Rez.Drawables.DomeIcon) as BitmapResource;
        _title = Res.str(Rez.Strings.MenuSalah).toUpper();
        _pausedTitle = Res.str(Rez.Strings.PausedTitle);
        _of = Res.str(Rez.Strings.OfLabel);
        _remaining = Res.str(Rez.Strings.ChipRemaining);
        _notSaved = Res.str(Rez.Strings.ChipNotSaved);
        _phrases = [
            Res.str(Rez.Strings.PhraseSubhanAllah).toUpper(),
            Res.str(Rez.Strings.PhraseAlhamdulillah).toUpper(),
            Res.str(Rez.Strings.PhraseAllahuAkbar).toUpper()
        ] as Array<String>;
    }

    function onLayout(dc as Dc) as Void {
        _metrics = new LayoutMetrics(dc);
    }

    function onShow() as Void {
        _counting.onViewShown();
    }

    function onHide() as Void {
        _counting.onViewHidden();
    }

    function onUpdate(dc as Dc) as Void {
        var m = _metrics;
        if (m == null) {
            m = new LayoutMetrics(dc);
            _metrics = m;
        }
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();
        if (!_salah.hasSession()) {
            return;
        }

        var paused = _salah.isPaused();
        var stage = _salah.stageIndex();
        var inStage = _salah.stageCount();
        var size = Constants.SALAH_STAGE_SIZE;

        var fraction = inStage.toFloat() / size.toFloat();
        CounterRenderer.drawRing(dc, m, fraction, paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_EMERALD);
        CounterRenderer.drawHeader(dc, m, _dome, paused ? _pausedTitle : _title);
        CounterRenderer.drawPill(dc, m, _phrases[stage], paused);
        CounterRenderer.drawCount(dc, m, CounterRenderer.Y_COUNT_WITH_PILL, inStage, CounterRenderer.numberFontsWithPill(),
            paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT);
        CounterRenderer.drawGoal(dc, m, _of, size, paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT);

        if (_salah.isSaveFailing()) {
            CounterRenderer.drawChip(dc, m, _notSaved, Theme.COLOR_ERROR, Theme.COLOR_ERROR);
        } else {
            CounterRenderer.drawChip(dc, m, Lang.format(_remaining, [size - inStage]),
                paused ? Theme.COLOR_TEXT_MUTED : Theme.COLOR_EMERALD, paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT);
        }
        CounterRenderer.drawStageDots(dc, m, Constants.SALAH_STAGES, stage, paused);
    }
}
