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

(:test)
function testInkBounds(logger as Test.Logger) as Boolean {
    var st = new Style();
    st.unit = 2.0;
    st.gap = 4.0;
    var b = GlyphRenderer.inkBounds("1", st);
    Test.assertEqual(b[0], 4.0);
    Test.assertEqual(b[1], 12.0);
    // '2' cell starts at 14 units and its ink reaches x=10, so the right edge is 24 units.
    b = GlyphRenderer.inkBounds("12", st);
    Test.assertEqual(b[0], 4.0);
    Test.assertEqual(b[1], 48.0);
    return true;
}

(:test)
function testSubdivideSplitsLongSegments(logger as Test.Logger) as Boolean {
    var out = GlyphRenderer.subdivide([0.0, 0.0, 10.0, 0.0], 4.0);
    Test.assertEqual(out.size(), 8);
    Test.assertEqual(out[0], 0.0);
    Test.assert(out[2] > 3.3 && out[2] < 3.4);
    Test.assertEqual(out[6], 10.0);
    return true;
}

(:test)
function testSubdivideKeepsShortSegments(logger as Test.Logger) as Boolean {
    var out = GlyphRenderer.subdivide([0.0, 0.0, 2.0, 0.0, 2.0, 3.0], 4.0);
    Test.assertEqual(out.size(), 6);
    return true;
}

(:test)
function testRelaxPullsInteriorTowardNeighbours(logger as Test.Logger) as Boolean {
    var out = GlyphRenderer.relax([0.0, 0.0, 10.0, 10.0, 20.0, 0.0], 0.5);
    Test.assertEqual(out[0], 0.0);
    Test.assertEqual(out[1], 0.0);
    Test.assertEqual(out[2], 10.0);
    Test.assertEqual(out[3], 5.0);
    Test.assertEqual(out[4], 20.0);
    Test.assertEqual(out[5], 0.0);
    return true;
}

(:test)
function testOffsetPathMovesAlongNormal(logger as Test.Logger) as Boolean {
    var out = GlyphRenderer.offsetPath([0.0, 0.0, 10.0, 0.0, 20.0, 0.0], [1.0, 2.0, -1.0]);
    Test.assertEqual(out[0], 0.0);
    Test.assertEqual(out[1], 1.0);
    Test.assertEqual(out[2], 10.0);
    Test.assertEqual(out[3], 2.0);
    Test.assertEqual(out[4], 20.0);
    Test.assertEqual(out[5], -1.0);
    return true;
}
