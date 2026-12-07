import Toybox.Lang;
import Toybox.Test;

(:test)
function testFormatValues(logger as Test.Logger) as Boolean {
    var s = {:day=>7, :month=>12, :battery=>76.6, :steps=>12345, :calories=>1840, :hr=>64};
    Test.assertEqual(Fields.format(Fields.DATE, s), "7/12");
    Test.assertEqual(Fields.format(Fields.BATTERY, s), "77%");
    Test.assertEqual(Fields.format(Fields.STEPS, s), "12345");
    Test.assertEqual(Fields.format(Fields.CALORIES, s), "1840");
    Test.assertEqual(Fields.format(Fields.HEART_RATE, s), "64");
    return true;
}

(:test)
function testFormatNulls(logger as Test.Logger) as Boolean {
    var s = {:day=>28, :month=>12, :battery=>100.0, :steps=>null, :calories=>null, :hr=>null};
    Test.assertEqual(Fields.format(Fields.STEPS, s), "0");
    Test.assertEqual(Fields.format(Fields.CALORIES, s), "0");
    Test.assertEqual(Fields.format(Fields.HEART_RATE, s), "-");
    Test.assertEqual(Fields.format(Fields.BATTERY, s), "100%");
    return true;
}

(:test)
function testPickHeartRate(logger as Test.Logger) as Boolean {
    Test.assertEqual(Fields.pickHeartRate(70, 60), 70);
    Test.assertEqual(Fields.pickHeartRate(null, 60), 60);
    Test.assert(Fields.pickHeartRate(null, 255) == null);
    Test.assert(Fields.pickHeartRate(null, null) == null);
    return true;
}

(:test)
function testColors(logger as Test.Logger) as Boolean {
    var c = Fields.colors(Fields.STEPS, Config.CLASSIC);
    Test.assertEqual(c[0], 0xFF4040);
    Test.assertEqual(c[1], 0xFFFFFF);
    c = Fields.colors(Fields.STEPS, Config.PER_FIELD);
    Test.assertEqual(c[0], 0x8CE99A);
    Test.assertEqual(c[1], 0x8CE99A);
    return true;
}

(:test)
function testSlotCenters(logger as Test.Logger) as Boolean {
    var p = Layout.slotCenter(0, 390, 390);
    Test.assert(p[0] < 195 && p[1] < 195);
    p = Layout.slotCenter(3, 390, 390);
    Test.assert(p[0] > 195 && p[1] > 195);
    return true;
}

(:test)
function testFitUnitShrinks(logger as Test.Logger) as Boolean {
    Test.assertEqual(Layout.fitUnit(40.0, 2.0, 120.0), 2.0);
    Test.assertEqual(Layout.fitUnit(100.0, 2.0, 120.0), 1.2);
    return true;
}

(:test)
function testSideBySideSlotsLeaveAGap(logger as Test.Logger) as Boolean {
    var w = 390;
    var gap = Layout.slotCenter(1, w, w)[0] - Layout.slotCenter(0, w, w)[0] - Layout.SLOT_MAX_W * w;
    Test.assert(gap >= 0.05 * w);
    return true;
}

(:test)
function testWidestSamples(logger as Test.Logger) as Boolean {
    Test.assertEqual(Fields.widest(Fields.DATE), "28/12");
    Test.assertEqual(Fields.widest(Fields.BATTERY), "100%");
    Test.assertEqual(Fields.widest(Fields.STEPS), "99999");
    Test.assertEqual(Fields.widest(Fields.HEART_RATE), "188");
    Test.assertEqual(Fields.widest(Fields.CALORIES), "9999");
    return true;
}

(:test)
function testSharedUnitIsSmallestFit(logger as Test.Logger) as Boolean {
    Test.assertEqual(Layout.sharedUnit([40.0, 100.0], 2.0, 120.0), 1.2);
    Test.assertEqual(Layout.sharedUnit([40.0], 2.0, 120.0), 2.0);
    return true;
}

(:test)
function testIconInk(logger as Test.Logger) as Boolean {
    var b = Glyphs.iconInk(Glyphs.ICON_BATTERY);
    Test.assertEqual(b[0], 5);
    Test.assertEqual(b[1], 11);
    b = Glyphs.iconInk(Glyphs.ICON_CALENDAR);
    Test.assertEqual(b[0], 0);
    Test.assertEqual(b[1], 12);
    return true;
}

(:test)
function testSlotPartsIconLeft(logger as Test.Logger) as Boolean {
    // centre 100, icon 10 wide, gap 4, text 30 wide: total 44, starts at 78.
    var p = Layout.slotParts(false, 100.0, 10.0, 4.0, 30.0);
    Test.assertEqual(p[0], 78.0);
    Test.assertEqual(p[1], 92.0);
    return true;
}

(:test)
function testSlotPartsIconRight(logger as Test.Logger) as Boolean {
    var p = Layout.slotParts(true, 100.0, 10.0, 4.0, 30.0);
    Test.assertEqual(p[0], 112.0);
    Test.assertEqual(p[1], 78.0);
    return true;
}
