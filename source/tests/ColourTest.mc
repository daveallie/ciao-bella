import Toybox.Lang;
import Toybox.Test;

function distinctCount(cols as Array<Number>) as Number {
    var seen = [] as Array<Number>;
    for (var i = 0; i < cols.size(); i++) {
        if (seen.indexOf(cols[i]) < 0) {
            seen.add(cols[i]);
        }
    }
    return seen.size();
}

(:test)
function testAtMostOneColourReuse(logger as Test.Logger) as Boolean {
    var sawRepeat = false;
    for (var seed = 1; seed <= 300; seed++) {
        var cols = Palette.pickColours(4, new Rng(mixSeed(seed)));
        Test.assertEqual(cols.size(), 4);
        var d = distinctCount(cols);
        Test.assert(d >= 3);
        if (d == 3) {
            sawRepeat = true;
        }
    }
    // One reuse is still allowed, so it should happen sometimes.
    Test.assert(sawRepeat);
    return true;
}

(:test)
function testColonColourIsUnusedByDigits(logger as Test.Logger) as Boolean {
    for (var seed = 1; seed <= 300; seed++) {
        var rng = new Rng(mixSeed(seed));
        var digits = Palette.pickColours(4, rng);
        var colon = Palette.unusedColour(digits, rng);
        Test.assert(digits.indexOf(colon) < 0);
        Test.assert(Palette.CRAYONS.indexOf(colon) >= 0);
    }
    return true;
}
