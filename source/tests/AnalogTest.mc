import Toybox.Lang;
import Toybox.Math;
import Toybox.Test;

function near(a as Float, b as Float) as Boolean {
    return (a - b).abs() < 0.001;
}

(:test)
function testHandAnglesOnTheHour(logger as Test.Logger) as Boolean {
    var a = Analog.handAngles(3, 0);
    Test.assert(near(a[0], Math.PI / 2));
    Test.assert(near(a[1], 0.0));
    a = Analog.handAngles(12, 0);
    Test.assert(near(a[0], 0.0));
    Test.assert(near(a[1], 0.0));
    a = Analog.handAngles(0, 0);
    Test.assert(near(a[0], 0.0));
    Test.assert(near(a[1], 0.0));
    return true;
}

(:test)
function testHourHandIncludesMinutes(logger as Test.Logger) as Boolean {
    Test.assert(near(Analog.handAngles(15, 30)[0], 3.5 * Math.PI / 6));
    var a = Analog.handAngles(23, 59);
    Test.assert(near(a[0], (11 + 59 / 60.0) * Math.PI / 6));
    Test.assert(near(a[1], 59 * Math.PI / 30));
    return true;
}

(:test)
function testDialPoint(logger as Test.Logger) as Boolean {
    var p = Analog.dialPoint(0.0, 10.0, 50.0, 50.0);
    Test.assert(near(p[0], 50.0) && near(p[1], 40.0));
    p = Analog.dialPoint(Math.PI / 2, 10.0, 50.0, 50.0);
    Test.assert(near(p[0], 60.0) && near(p[1], 50.0));
    p = Analog.dialPoint(Math.PI, 10.0, 50.0, 50.0);
    Test.assert(near(p[0], 50.0) && near(p[1], 60.0));
    return true;
}

function assertNumbers(actual as Array<Number>, expected as Array<Number>) as Void {
    Test.assertEqual(actual.size(), expected.size());
    for (var i = 0; i < expected.size(); i++) {
        Test.assertEqual(actual[i], expected[i]);
    }
}

(:test)
function testRadialStroke(logger as Test.Logger) as Boolean {
    var s = Analog.radialStroke(0, 20);
    Test.assertEqual(s.size(), 1);
    assertNumbers(s[0], [20, 20, 20, 0]);
    assertNumbers(Analog.radialStroke(15, 20)[0], [20, 5, 20, 0]);
    return true;
}

(:test)
function testDialColoursDistinct(logger as Test.Logger) as Boolean {
    for (var seed = 1; seed <= 300; seed++) {
        var c = Analog.dialColours(new Rng(mixSeed(seed)));
        Test.assertEqual(c.size(), 7);
        var numerals = c.slice(0, 4);
        Test.assert(distinctCount(numerals) >= 3);
        Test.assertEqual(distinctCount(c.slice(4, 7)), 3);
        for (var i = 4; i < 7; i++) {
            Test.assert(numerals.indexOf(c[i]) < 0);
        }
        for (var i = 0; i < 7; i++) {
            Test.assert(Palette.CRAYONS.indexOf(c[i]) >= 0);
        }
    }
    return true;
}

(:test)
function testArrowStroke(logger as Test.Logger) as Boolean {
    var s = Analog.arrowStroke(0, 20, 4);
    Test.assertEqual(s.size(), 3);
    assertNumbers(s[0], [20, 20, 20, 0]);
    assertNumbers(s[1], [16, 4, 20, 0]);
    assertNumbers(s[2], [24, 4, 20, 0]);
    return true;
}
