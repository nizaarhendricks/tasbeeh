import Toybox.Graphics;
import Toybox.Lang;

module TextUtils {

    // Removes leading and trailing spaces, tabs and line breaks.
    function trim(text as String) as String {
        var chars = text.toCharArray();
        var start = 0;
        var end = chars.size();
        while (start < end && isSpace(chars[start])) {
            start += 1;
        }
        while (end > start && isSpace(chars[end - 1])) {
            end -= 1;
        }
        return (start == 0 && end == chars.size()) ? text : text.substring(start, end) as String;
    }

    // Space, tab, line feed or carriage return.
    function isSpace(c as Char) as Boolean {
        var code = c.toNumber();
        return code == 32 || code == 9 || code == 10 || code == 13;
    }

    // Splits text into at most `maxLines` lines that fit `maxWidth`, breaking
    // at spaces. A final line that still does not fit ends with "...".
    function wrap(dc as Dc, text as String, font as FontType, maxWidth as Number, maxLines as Number) as Array<String> {
        var lines = [] as Array<String>;
        var words = split(text);
        var current = "";
        for (var i = 0; i < words.size(); i++) {
            var candidate = (current.length() == 0) ? words[i] : current + " " + words[i];
            if (dc.getTextWidthInPixels(candidate, font) <= maxWidth || current.length() == 0) {
                current = candidate;
            } else {
                lines.add(current);
                current = words[i];
                if (lines.size() == maxLines) {
                    break;
                }
            }
        }
        if (lines.size() < maxLines && current.length() > 0) {
            lines.add(current);
        } else if (lines.size() == maxLines && current.length() > 0) {
            lines[maxLines - 1] = lines[maxLines - 1] + "...";
        }
        return lines;
    }

    // Shortens `name` with "..." until "name + suffix" fits `maxWidth`,
    // so the suffix (e.g. ": 4") is always visible.
    function fitWithSuffix(dc as Dc, name as String, suffix as String, font as FontType, maxWidth as Number) as String {
        if (dc.getTextWidthInPixels(name + suffix, font) <= maxWidth) {
            return name + suffix;
        }
        var chars = name.toCharArray();
        for (var len = chars.size() - 1; len > 0; len--) {
            var candidate = trim(name.substring(0, len) as String) + "..." + suffix;
            if (dc.getTextWidthInPixels(candidate, font) <= maxWidth) {
                return candidate;
            }
        }
        return suffix;
    }

    function split(text as String) as Array<String> {
        var words = [] as Array<String>;
        var chars = text.toCharArray();
        var word = "";
        for (var i = 0; i < chars.size(); i++) {
            if (isSpace(chars[i])) {
                if (word.length() > 0) {
                    words.add(word);
                    word = "";
                }
            } else {
                word += chars[i].toString();
            }
        }
        if (word.length() > 0) {
            words.add(word);
        }
        return words;
    }
}
