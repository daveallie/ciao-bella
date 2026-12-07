import Toybox.Lang;
import Toybox.Test;

(:test)
function testRngDeterministic(logger as Test.Logger) as Boolean {
    var a = new Rng(42);
    var b = new Rng(42);
    for (var i = 0; i < 20; i++) {
        Test.assertEqual(a.next(), b.next());
    }
    return true;
}

(:test)
function testRngRanges(logger as Test.Logger) as Boolean {
    var r = new Rng(7);
    for (var i = 0; i < 200; i++) {
        var f = r.range(-0.9, 0.9);
        Test.assert(f >= -0.9 && f < 0.9);
        var p = r.pick(7);
        Test.assert(p >= 0 && p < 7);
    }
    return true;
}

(:test)
function testSeedStableWithinMinute(logger as Test.Logger) as Boolean {
    var g = new Regenerator(1);
    var s = g.seedFor(600);
    Test.assertEqual(g.seedFor(600), s);
    return true;
}

(:test)
function testSeedChangesOnMinute(logger as Test.Logger) as Boolean {
    var g = new Regenerator(1);
    var s = g.seedFor(600);
    Test.assertNotEqual(g.seedFor(601), s);
    return true;
}

(:test)
function testBumpChangesSeed(logger as Test.Logger) as Boolean {
    var g = new Regenerator(1);
    var s = g.seedFor(600);
    g.bump();
    Test.assertNotEqual(g.seedFor(600), s);
    return true;
}

(:test)
function testPickNeverReachesN(logger as Test.Logger) as Boolean {
    // This seed's first state is 2147483600, which rounds to 1.0 as a 32-bit float.
    var r = new Rng(966493075);
    Test.assert(r.pick(7) < 7);
    r = new Rng(966493075);
    Test.assert(r.range(-0.9, 0.9) < 0.9);
    return true;
}

(:test)
function testNextMinuteIsNotTheSameStreamShifted(logger as Test.Logger) as Boolean {
    var g = new Regenerator(1);
    var s = g.seedFor(600);
    var t = g.seedFor(601);
    Test.assertNotEqual(new Rng(s).next(), t);
    return true;
}
