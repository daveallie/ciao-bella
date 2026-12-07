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
function testSaturate(logger as Test.Logger) as Boolean {
    Test.assertEqual(Palette.saturate(0x808080, 0.5), 0x808080);
    Test.assertEqual(Palette.saturate(0xE8302A, 0.0), 0xE8302A);
    // Fully desaturated red becomes its own luminance grey.
    Test.assertEqual(Palette.saturate(0xFF0000, -1.0), 0x4C4C4C);
    // More saturation pushes channels away from grey, clamped to 0..255.
    Test.assertEqual(Palette.saturate(0xC04040, 1.0), 0xFF1919);
    return true;
}
