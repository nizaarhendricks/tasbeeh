import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Dhikr Library: one entry at a time.
//   dome, — DHIKR LIBRARY —
//   Arabic (pre-rendered)     built-in entries only; alone and centred in
//                             "Arabic only" mode (D12, default)
//   transliteration           "Arabic + transliteration" mode, and custom entries
//   meaning (up to two lines) same; "Custom" for phone entries
//   ( o TARGET 33 )
// UP/DOWN move between entries; position dots on the right.
class LibraryView extends WatchUi.View {
    private var _library as DhikrLibraryService;
    private var _selected as Number = 0;
    private var _metrics as LayoutMetrics? = null;
    private var _dome as BitmapResource;
    private var _title as String;
    private var _customLabel as String;
    private var _targetLabel as String;
    private var _noTarget as String;
    private var _arabic as BitmapResource? = null;
    private var _arabicFor as String = "";

    function initialize(library as DhikrLibraryService) {
        View.initialize();
        _library = library;
        _dome = WatchUi.loadResource(Rez.Drawables.DomeIcon) as BitmapResource;
        _title = Res.str(Rez.Strings.MenuLibrary).toUpper();
        _customLabel = Res.str(Rez.Strings.CustomLabel);
        _targetLabel = Res.str(Rez.Strings.ChipTarget);
        _noTarget = Res.str(Rez.Strings.NoTarget).toUpper();
    }

    function onLayout(dc as Dc) as Void {
        _metrics = new LayoutMetrics(dc);
    }

    function onShow() as Void {
        // Phone settings may have added or removed custom entries.
        var count = _library.entries().size();
        if (_selected >= count) {
            _selected = NumberUtils.maxOf(0, count - 1);
        }
    }

    function moveSelection(delta as Number) as Void {
        _selected = NumberUtils.wrapIndex(_selected + delta, _library.entries().size());
        WatchUi.requestUpdate();
    }

    function getSelected() as Dhikr? {
        var entries = _library.entries();
        return (entries.size() == 0) ? null : entries[_selected];
    }

    function onUpdate(dc as Dc) as Void {
        var m = _metrics;
        if (m == null) {
            m = new LayoutMetrics(dc);
            _metrics = m;
        }
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();
        CounterRenderer.drawHeader(dc, m, _dome, _title);

        var entry = getSelected();
        if (entry == null) {
            return;
        }

        var showLatin = getApp().getSettings().showsTransliteration();
        if (entry.arabic != null && !showLatin) {
            // Arabic only (D12): the Arabic alone, centred.
            var alone = arabicFor(entry);
            dc.drawBitmap(m.centerX - alone.getWidth() / 2, m.pctHeight(53) - alone.getHeight() / 2, alone);
            drawFooter(dc, m, entry);
            return;
        }

        var nameY;
        if (entry.arabic != null) {
            var arabic = arabicFor(entry);
            dc.drawBitmap(m.centerX - arabic.getWidth() / 2, m.pctHeight(41) - arabic.getHeight() / 2, arabic);
            nameY = m.pctHeight(55);
        } else {
            nameY = m.pctHeight(47);
        }

        var nameMax = 2 * m.halfWidthAt(nameY) - m.pctWidth(14);
        var nameFont = DrawingUtils.pickFittingFont(dc, entry.name,
            [Theme.FONT_ITEM, Theme.FONT_ITEM_NEIGHBOUR, Theme.FONT_CAPTION] as Array<FontType>, nameMax);
        dc.setColor(Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, nameY, nameFont, entry.name, Theme.JUSTIFY_CENTER);

        var detailY = nameY + dc.getFontHeight(nameFont) / 2 + dc.getFontHeight(Theme.FONT_CAPTION) / 2;
        dc.setColor(Theme.COLOR_TEXT_SECONDARY, Graphics.COLOR_TRANSPARENT);
        if (entry.isCustom) {
            dc.drawText(m.centerX, detailY, Theme.FONT_CAPTION, _customLabel, Theme.JUSTIFY_CENTER);
        } else {
            var lineH = dc.getFontHeight(Theme.FONT_CAPTION);
            var lines = TextUtils.wrap(dc, entry.meaning, Theme.FONT_CAPTION, 2 * m.halfWidthAt(detailY + lineH) - m.pctWidth(4), 2);
            for (var i = 0; i < lines.size(); i++) {
                dc.drawText(m.centerX, detailY + i * lineH, Theme.FONT_CAPTION, lines[i], Theme.JUSTIFY_CENTER);
            }
        }

        drawFooter(dc, m, entry);
    }

    // Target chip and position dots.
    private function drawFooter(dc as Dc, m as LayoutMetrics, entry as Dhikr) as Void {
        var target = _library.targetFor(entry.id);
        var chipText = (target == 0) ? _noTarget : Lang.format(_targetLabel, [NumberUtils.formatThousands(target)]);
        // Slightly lower than on the counters so two-line meanings stay clear.
        CounterRenderer.drawChipAt(dc, m, chipText, Theme.COLOR_EMERALD, Theme.COLOR_TEXT, 86);
        DrawingUtils.drawScrollDots(dc, m, _library.entries().size(), _selected);
    }

    // Loads the Arabic bitmap for the selected entry only, so memory holds
    // one image at a time.
    private function arabicFor(entry as Dhikr) as BitmapResource {
        var cached = _arabic;
        if (cached != null && _arabicFor.equals(entry.id)) {
            return cached;
        }
        var bitmap = WatchUi.loadResource(entry.arabic as ResourceId) as BitmapResource;
        _arabic = bitmap;
        _arabicFor = entry.id;
        return bitmap;
    }
}
