import Toybox.Lang;

module Palette {
    const RED = 0xFF8A80;
    const ORANGE = 0xFFB26B;
    const YELLOW = 0xFFE066;
    const GREEN = 0x8CE99A;
    const LIGHT_BLUE = 0x74C0FC;
    const VIOLET = 0xB197FC;
    const PINK = 0xF783AC;

    const PASTELS = [RED, ORANGE, YELLOW, GREEN, LIGHT_BLUE, VIOLET, PINK];

    function dim(color as Number, factor as Float) as Number {
        var r = (((color >> 16) & 0xFF) * factor).toNumber();
        var g = (((color >> 8) & 0xFF) * factor).toNumber();
        var b = ((color & 0xFF) * factor).toNumber();
        return (r << 16) | (g << 8) | b;
    }
}
