import Toybox.Lang;
import Toybox.Math;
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
    Test.assertEqual(c[0], 0x7DC23A);
    Test.assertEqual(c[1], 0x7DC23A);
    return true;
}

(:test)
function testSlotCenters(logger as Test.Logger) as Boolean {
    var p = Layout.slotCenter(0, 390, 390, Config.DIGITAL);
    Test.assert(p[0] < 195 && p[1] < 195);
    p = Layout.slotCenter(3, 390, 390, Config.DIGITAL);
    Test.assert(p[0] > 195 && p[1] > 195);
    return true;
}

(:test)
function testAnalogSlotCentres(logger as Test.Logger) as Boolean {
    var d = (0.29 * 390 * Math.sin(Math.PI / 4)).toFloat();
    var dy = (0.16 * 390).toFloat();
    var expected = [[195 - d, 195 - dy], [195 + d, 195 - dy], [195 - d, 195 + dy], [195 + d, 195 + dy]];
    for (var slot = 0; slot < 4; slot++) {
        var p = Layout.slotCenter(slot, 390, 390, Config.ANALOG);
        Test.assert(near(p[0], expected[slot][0]));
        Test.assert(near(p[1], expected[slot][1]));
    }
    return true;
}

(:test)
function testInnerEdge(logger as Test.Logger) as Boolean {
    Test.assertEqual(Layout.innerEdge(100.0, true, 40.0), 120.0);
    Test.assertEqual(Layout.innerEdge(300.0, false, 40.0), 280.0);
    return true;
}

(:test)
function testFitUnitShrinks(logger as Test.Logger) as Boolean {
    Test.assertEqual(Layout.fitUnit(40.0, 2.0, 120.0), 2.0);
    Test.assertEqual(Layout.fitUnit(100.0, 2.0, 120.0), 1.2);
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
function testAnchoredPartsLeftSlot(logger as Test.Logger) as Boolean {
    // Centre line 200, half-gap 10: left slot's icon ends at 190, value ends a gap of 4 before the icon.
    var p = Layout.anchoredParts(true, 200.0, 10.0, 12.0, 4.0, 30.0);
    Test.assertEqual(p[0], 178.0);
    Test.assertEqual(p[1], 144.0);
    return true;
}

(:test)
function testAnchoredPartsRightSlot(logger as Test.Logger) as Boolean {
    var p = Layout.anchoredParts(false, 200.0, 10.0, 12.0, 4.0, 30.0);
    Test.assertEqual(p[0], 210.0);
    Test.assertEqual(p[1], 226.0);
    return true;
}

(:test)
function testAnalogFieldsClearTicks(logger as Test.Logger) as Boolean {
    var types = Config.SLOT_DEFAULTS;
    var sizes = [390, 260];
    for (var s = 0; s < sizes.size(); s++) {
        var w = sizes[s];
        var style = fieldStyle(w);
        var widths = [] as Array<Float>;
        for (var i = 0; i < types.size(); i++) {
            widths.add(Layout.fieldUnits(Fields.widest(types[i]), style));
        }
        var unit = Layout.sharedUnit(widths, style.unit, Layout.ANALOG_SLOT_MAX_W * w);
        var hs = handStyle(w);
        var tickEdge = Analog.TICK_INNER * hs.unit - (Analog.tickWeight(w) / 2.0 + hs.wobble * hs.unit);
        var pen = style.weight / 2.0 + (style.wobble + style.lift) * unit;
        for (var slot = 0; slot < 4; slot++) {
            // The widest value is centred on the slot, so its outer corner is half its width out.
            var c = Layout.slotCenter(slot, w, w, Config.ANALOG);
            var dx = (w / 2.0 - c[0]).abs() + widths[slot] * unit / 2.0;
            var dy = (w / 2.0 - c[1]).abs() + Glyphs.GLYPH_H / 2.0 * unit;
            Test.assert(Math.sqrt(dx * dx + dy * dy) + pen < tickEdge);
        }
    }
    return true;
}
