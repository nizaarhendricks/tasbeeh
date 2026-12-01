import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Time;
import Toybox.WatchUi;

// Home screen: app identity and date at the top, then a vertical carousel of
// destinations with the selected entry centred in an emerald pill.
// When a session is open, a "Continue" entry is added first and selected
// (D13); while it is selected, two lines below the list say what continues.
class HomeView extends WatchUi.View {
    private var _baseItems as Array<Number>;
    private var _baseLabels as Array<String>;
    private var _continueLabel as String;
    private var _items as Array<Number>;
    private var _labels as Array<String>;
    private var _hasContinue as Boolean = false;
    private var _title as String;
    private var _dateLabel as String = "";
    private var _resumeName as String = "";
    private var _resumeDetail as String = "";
    private var _selected as Number = 0;
    private var _metrics as LayoutMetrics? = null;
    private var _selectedFont as FontType = Graphics.FONT_MEDIUM;

    function initialize() {
        View.initialize();
        _baseItems = Navigator.homeDestinations();
        _baseLabels = [] as Array<String>;
        for (var i = 0; i < _baseItems.size(); i++) {
            _baseLabels.add(Navigator.titleFor(_baseItems[i]));
        }
        _continueLabel = Res.str(Rez.Strings.MenuContinue);
        _items = _baseItems;
        _labels = _baseLabels;
        _title = (WatchUi.loadResource(Rez.Strings.AppName) as String).toUpper();
    }

    function onLayout(dc as Dc) as Void {
        prepareLayout(dc);
    }

    // Measures the screen once and chooses a single selected-entry font that
    // fits every label, so the pill text never changes size while scrolling.
    private function prepareLayout(dc as Dc) as LayoutMetrics {
        var m = new LayoutMetrics(dc);
        _metrics = m;
        var allLabels = [] as Array<String>;
        allLabels.addAll(_baseLabels);
        allLabels.add(_continueLabel);
        _selectedFont = DrawingUtils.pickFontFittingAll(dc, allLabels,
            [Theme.FONT_ITEM_SELECTED, Theme.FONT_ITEM, Theme.FONT_ITEM_NEIGHBOUR] as Array<FontType>,
            pillWidth(m) - m.pctWidth(8));
        return m;
    }

    private function pillWidth(m as LayoutMetrics) as Number {
        return m.pctWidth(74);
    }

    function onShow() as Void {
        _dateLabel = DateUtils.formatHeaderDate(Time.now());
        _resumeName = "";
        _resumeDetail = "";
        var session = getApp().getCountingService().getSession();
        var hasContinue = session != null && session.count > 0;
        if (hasContinue != _hasContinue) {
            // Continue appeared or went away: rebuild the list and select its
            // first entry (Continue when present).
            _hasContinue = hasContinue;
            if (hasContinue) {
                _items = [Navigator.DEST_CONTINUE] as Array<Number>;
                _items.addAll(_baseItems);
                _labels = [_continueLabel] as Array<String>;
                _labels.addAll(_baseLabels);
            } else {
                _items = _baseItems;
                _labels = _baseLabels;
            }
            _selected = 0;
        }
        if (session != null && session.count > 0) {
            // Two lines: the full name, then the progress.
            _resumeName = CounterMenus.sessionName(session);
            var detail = CounterMenus.progressDetail(session);
            _resumeDetail = session.isPaused() ? Lang.format(Res.str(Rez.Strings.CaptionPaused), [detail]) : detail;
        }
    }

    function moveSelection(delta as Number) as Void {
        _selected = NumberUtils.wrapIndex(_selected + delta, _items.size());
        WatchUi.requestUpdate();
    }

    function getSelectedDestination() as Number {
        return _items[_selected];
    }

    function onUpdate(dc as Dc) as Void {
        var m = _metrics;
        if (m == null) {
            m = prepareLayout(dc);
        }
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();

        drawHeader(dc, m);
        drawCarousel(dc, m);
        DrawingUtils.drawScrollDots(dc, m, _items.size(), _selected);
        // What Continue will open, shown while Continue is selected.
        if (_resumeName.length() > 0 && _items[_selected] == Navigator.DEST_CONTINUE) {
            drawResumeCaption(dc, m);
        }
    }

    // Open session, on two lines below the list: the name in emerald, the
    // progress in grey. Only an unusually long name is shortened.
    private function drawResumeCaption(dc as Dc, m as LayoutMetrics) as Void {
        var nameY = m.pctHeight(81);
        var detailY = m.pctHeight(88);
        var name = TextUtils.fitWithSuffix(dc, _resumeName, "", Theme.FONT_CAPTION,
            2 * m.halfWidthAt(nameY) - m.pctWidth(6));
        dc.setColor(Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, nameY, Theme.FONT_CAPTION, name, Theme.JUSTIFY_CENTER);
        dc.setColor(Theme.COLOR_TEXT_SECONDARY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, detailY, Theme.FONT_CAPTION, _resumeDetail, Theme.JUSTIFY_CENTER);
    }

    private function drawHeader(dc as Dc, m as LayoutMetrics) as Void {
        var titleY = m.pctHeight(15);
        dc.setColor(Theme.COLOR_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, titleY, Theme.FONT_CAPTION, _title, Theme.JUSTIFY_CENTER);

        var dateY = titleY + dc.getFontHeight(Theme.FONT_CAPTION);
        dc.setColor(Theme.COLOR_TEXT_SECONDARY, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, dateY, Theme.FONT_CAPTION, _dateLabel, Theme.JUSTIFY_CENTER);
    }

    private function drawCarousel(dc as Dc, m as LayoutMetrics) as Void {
        var count = _items.size();
        var rowY = m.centerY + m.pctHeight(4);

        // Selected entry inside an emerald pill.
        var pillW = pillWidth(m);
        var label = _labels[_selected];
        var selFont = _selectedFont;
        var pillH = dc.getFontHeight(selFont) + m.pctHeight(6);

        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setPenWidth(NumberUtils.maxOf(2, m.width / 130));
        dc.setColor(Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
        dc.drawRoundedRectangle(m.centerX - pillW / 2, rowY - pillH / 2, pillW, pillH, pillH / 2);
        dc.setPenWidth(1);

        dc.setColor(Theme.COLOR_TEXT, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, rowY, selFont, label, Theme.JUSTIFY_CENTER);

        // Neighbouring entries above and below, dimmed.
        if (count < 2) {
            return;
        }
        var neighbourH = dc.getFontHeight(Theme.FONT_ITEM_NEIGHBOUR);
        var gap = pillH / 2 + neighbourH / 2 + m.pctHeight(3);
        dc.setColor(Theme.COLOR_TEXT_SECONDARY, Graphics.COLOR_TRANSPARENT);
        drawFittedLine(dc, m, _labels[NumberUtils.wrapIndex(_selected - 1, count)], rowY - gap);
        drawFittedLine(dc, m, _labels[NumberUtils.wrapIndex(_selected + 1, count)], rowY + gap);
    }

    // Draws a centred line of text, shrinking the font if it would cross the bezel.
    private function drawFittedLine(dc as Dc, m as LayoutMetrics, text as String, y as Number) as Void {
        var maxW = 2 * m.halfWidthAt(y) - m.pctWidth(10);
        var font = DrawingUtils.pickFittingFont(dc, text,
            [Theme.FONT_ITEM_NEIGHBOUR, Theme.FONT_CAPTION] as Array<FontType>, maxW);
        dc.drawText(m.centerX, y, font, text, Theme.JUSTIFY_CENTER);
    }
}
