import Toybox.Lang;
import Toybox.Test;

(:test)
function testDefaultSlots(logger as Test.Logger) as Boolean {
    Test.assertEqual(Config.slotType(-1, 0), Fields.DATE);
    Test.assertEqual(Config.slotType(-1, 1), Fields.BATTERY);
    Test.assertEqual(Config.slotType(-1, 2), Fields.STEPS);
    Test.assertEqual(Config.slotType(-1, 3), Fields.HEART_RATE);
    return true;
}

(:test)
function testExplicitAndNone(logger as Test.Logger) as Boolean {
    Test.assertEqual(Config.slotType(Fields.CALORIES, 0), Fields.CALORIES);
    Test.assertEqual(Config.slotType(-2, 3), Fields.NONE);
    return true;
}

(:test)
function testUnknownSlotValueIsDefault(logger as Test.Logger) as Boolean {
    Test.assertEqual(Config.slotType(99, 1), Fields.BATTERY);
    Test.assertEqual(Config.slotType(-7, 2), Fields.STEPS);
    return true;
}

(:test)
function testColorMode(logger as Test.Logger) as Boolean {
    Test.assertEqual(Config.colorMode(-1), Config.CLASSIC);
    Test.assertEqual(Config.colorMode(1), Config.PER_FIELD);
    Test.assertEqual(Config.colorMode(5), Config.CLASSIC);
    return true;
}

(:test)
function testClockStyle(logger as Test.Logger) as Boolean {
    Test.assertEqual(Config.clockStyleFor(-1), Config.DIGITAL);
    Test.assertEqual(Config.clockStyleFor(0), Config.DIGITAL);
    Test.assertEqual(Config.clockStyleFor(1), Config.ANALOG);
    Test.assertEqual(Config.clockStyleFor(7), Config.DIGITAL);
    return true;
}
