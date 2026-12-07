import Toybox.Lang;

module Palette {
    // Wax-crayon colours; blue is lifted from the real crayon so it reads on a black screen.
    const RED = 0xE8302A;
    const ORANGE = 0xFF7A1F;
    const YELLOW = 0xFFD92E;
    const GREEN = 0x7DC23A;
    const LIGHT_BLUE = 0x3FB4E8;
    const BLUE = 0x3D7BE0;
    const PINK = 0xF03E8A;

    const CRAYONS = [RED, ORANGE, YELLOW, GREEN, LIGHT_BLUE, BLUE, PINK];

    function dim(color as Number, factor as Float) as Number {
        var r = (((color >> 16) & 0xFF) * factor).toNumber();
        var g = (((color >> 8) & 0xFF) * factor).toNumber();
        var b = ((color & 0xFF) * factor).toNumber();
        return (r << 16) | (g << 8) | b;
    }
}
