import Toybox.Lang;
import Toybox.Test;

(:test)
function testFormatTime12h(logger as Test.Logger) as Boolean {
    Test.assertEqual(formatTime(0, 5, false), "12:05");
    Test.assertEqual(formatTime(12, 0, false), "12:00");
    Test.assertEqual(formatTime(13, 42, false), "1:42");
    return true;
}

(:test)
function testFormatTime24h(logger as Test.Logger) as Boolean {
    Test.assertEqual(formatTime(0, 5, true), "00:05");
    Test.assertEqual(formatTime(7, 9, true), "07:09");
    Test.assertEqual(formatTime(23, 59, true), "23:59");
    return true;
}

(:test)
function testDim(logger as Test.Logger) as Boolean {
    Test.assertEqual(Palette.dim(0xFF8040, 0.5), 0x7F4020);
    return true;
}

(:test)
function testLowPowerLookOnlyWithBurnInProtection(logger as Test.Logger) as Boolean {
    Test.assert(useLowPowerLook(true, true));
    Test.assert(!useLowPowerLook(true, false));
    Test.assert(!useLowPowerLook(false, true));
    return true;
}
