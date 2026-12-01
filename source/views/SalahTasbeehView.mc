import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Salah Tasbeeh screen: dome and gold title "SALAH TASBEEH", the current phrase
// in Arabic (white on black, with its transliteration below in Arabic +
// transliteration mode, D12), the count within the stage, "of 33", a status
// chip and one dot per stage. A completed stage shows as the phrase changing
// and its dot filling (D9). The ring shows
// progress through the current stage. All stage decisions come from
// SalahTasbeehService.
class SalahTasbeehView extends WatchUi.View {
    private var _salah as SalahTasbeehService;
    private var _counting as CountingService;
    private var _metrics as LayoutMetrics? = null;
    private var _title as String;
    private var _pausedTitle as String;
    private var _of as String;
    private var _remaining as String;
    private var _notSaved as String;
    private var _phrases as Array<String>;
    private var _dome as BitmapResource;
    private var _arabic as BitmapResource? = null;
    private var _arabicDim as BitmapResource? = null;
    private var _arabicStage as Number = -1;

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
            Res.str(Rez.Strings.PhraseSubhanAllah),
            Res.str(Rez.Strings.PhraseAlhamdulillah),
            Res.str(Rez.Strings.PhraseAllahuAkbar)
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
        var withLatin = getApp().getSettings().showsTransliteration();
        CounterRenderer.drawArabic(dc, m, arabicForStage(stage, paused), withLatin ? _phrases[stage] : null);
        CounterRenderer.drawCount(dc, m, CounterRenderer.countYWithArabic(withLatin), inStage,
            CounterRenderer.numberFontsWithArabic(withLatin), paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT);
        CounterRenderer.drawGoalAt(dc, m, _of, size, paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT,
            CounterRenderer.Y_GOAL_WITH_ARABIC);

        if (_salah.isSaveFailing()) {
            CounterRenderer.drawChipAt(dc, m, _notSaved, Theme.COLOR_ERROR, Theme.COLOR_ERROR, CounterRenderer.Y_CHIP_WITH_ARABIC);
        } else {
            CounterRenderer.drawChipAt(dc, m, Lang.format(_remaining, [size - inStage]),
                paused ? Theme.COLOR_TEXT_MUTED : Theme.COLOR_EMERALD, paused ? Theme.COLOR_TEXT_SECONDARY : Theme.COLOR_TEXT,
                CounterRenderer.Y_CHIP_WITH_ARABIC);
        }
        CounterRenderer.drawStageDots(dc, m, Constants.SALAH_STAGES, stage, paused);
    }

    // Arabic of the current phrase (normal or paused), from the library
    // entries Salah Tasbeeh uses: subhanallah, alhamdulillah, allahuakbar.
    private function arabicForStage(stage as Number, paused as Boolean) as BitmapResource {
        if (_arabicStage != stage) {
            var ids = ["subhanallah", "alhamdulillah", "allahuakbar"] as Array<String>;
            var entry = getApp().getLibrary().find(ids[stage]) as Dhikr;
            _arabic = WatchUi.loadResource(entry.arabicCounter as ResourceId) as BitmapResource;
            _arabicDim = WatchUi.loadResource(entry.arabicCounterDim as ResourceId) as BitmapResource;
            _arabicStage = stage;
        }
        return (paused ? _arabicDim : _arabic) as BitmapResource;
    }
}
