import Toybox.Lang;
import Toybox.Test;

(:test)
function testAllCharsHaveGlyphs(logger as Test.Logger) as Boolean {
    var chars = "0123456789/-%".toCharArray();
    for (var i = 0; i < chars.size(); i++) {
        Test.assert(Glyphs.strokes(chars[i]) != null);
    }
    return true;
}

(:test)
function testGlyphPointsInGrid(logger as Test.Logger) as Boolean {
    var chars = "0123456789:/-%".toCharArray();
    for (var i = 0; i < chars.size(); i++) {
        var s = Glyphs.strokes(chars[i]);
        if (s == null) {
            continue;
        }
        for (var j = 0; j < s.size(); j++) {
            Test.assertEqual(s[j].size() % 2, 0);
            for (var k = 0; k < s[j].size(); k += 2) {
                Test.assert(s[j][k] >= 0 && s[j][k] <= 10 && s[j][k + 1] >= 0 && s[j][k + 1] <= 16);
            }
        }
    }
    return true;
}

(:test)
function testIconPointsInGrid(logger as Test.Logger) as Boolean {
    for (var id = Glyphs.ICON_CALENDAR; id <= Glyphs.ICON_FLAME; id++) {
        var s = Glyphs.icon(id);
        Test.assert(s.size() > 0);
        for (var j = 0; j < s.size(); j++) {
            for (var k = 0; k < s[j].size(); k += 2) {
                Test.assert(s[j][k] >= 0 && s[j][k] <= Glyphs.ICON_W && s[j][k + 1] >= 0 && s[j][k + 1] <= Glyphs.ICON_H);
            }
        }
    }
    return true;
}

(:test)
function testMeasure(logger as Test.Logger) as Boolean {
    var st = new Style();
    st.unit = 2.0;
    st.gap = 4.0;
    // "10" = 10 + 4 (gap) + 10 units = 24 units = 48 px
    Test.assertEqual(GlyphRenderer.measure("10", st), 48.0);
    return true;
}
