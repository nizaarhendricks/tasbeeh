import Toybox.Graphics;
import Toybox.Lang;
import Toybox.WatchUi;

// Custom target entry: five digits, the current one highlighted in white with
// an emerald underline.
class CustomTargetView extends WatchUi.View {
    private var _editor as TargetEditor;
    private var _title as String;
    private var _hint as String;
    private var _invalid as String;
    private var _showInvalid as Boolean = false;

    function initialize(editor as TargetEditor) {
        View.initialize();
        _editor = editor;
        _title = Res.str(Rez.Strings.CustomTargetTitle);
        _hint = Res.str(Rez.Strings.CustomTargetHint);
        _invalid = Res.str(Rez.Strings.InvalidTarget);
    }

    function setInvalid(invalid as Boolean) as Void {
        _showInvalid = invalid;
    }

    function onUpdate(dc as Dc) as Void {
        var m = new LayoutMetrics(dc);
        dc.setColor(Theme.COLOR_TEXT, Theme.COLOR_BACKGROUND);
        dc.clear();

        dc.setColor(Theme.COLOR_GOLD, Graphics.COLOR_TRANSPARENT);
        dc.drawText(m.centerX, m.pctHeight(24), Theme.FONT_ITEM_NEIGHBOUR, _title, Theme.JUSTIFY_CENTER);

        var font = Graphics.FONT_NUMBER_MEDIUM;
        var digitW = dc.getTextWidthInPixels("0", font);
        var gap = NumberUtils.maxOf(4, m.pctWidth(2));
        var cell = digitW + gap;
        var startX = m.centerX - (cell * Constants.TARGET_DIGITS - gap) / 2 + digitW / 2;
        var y = m.centerY;
        var underlineY = y + dc.getFontHeight(font) / 2;

        for (var i = 0; i < Constants.TARGET_DIGITS; i++) {
            var x = startX + i * cell;
            var current = (i == _editor.position());
            dc.setColor(current ? Theme.COLOR_TEXT : Theme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(x, y, font, _editor.digitAt(i).toString(), Theme.JUSTIFY_CENTER);
            if (current) {
                dc.setColor(Theme.COLOR_EMERALD, Graphics.COLOR_TRANSPARENT);
                dc.fillRectangle(x - digitW / 2, underlineY, digitW, NumberUtils.maxOf(3, m.pctHeight(1)));
            }
        }

        var messageY = m.pctHeight(76);
        if (_showInvalid) {
            dc.setColor(Theme.COLOR_ERROR, Graphics.COLOR_TRANSPARENT);
            dc.drawText(m.centerX, messageY, Theme.FONT_CAPTION, _invalid, Theme.JUSTIFY_CENTER);
        } else {
            dc.setColor(Theme.COLOR_TEXT_MUTED, Graphics.COLOR_TRANSPARENT);
            dc.drawText(m.centerX, messageY, Theme.FONT_CAPTION, _hint, Theme.JUSTIFY_CENTER);
        }
    }
}
