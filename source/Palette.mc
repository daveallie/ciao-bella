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

    // Random crayons for n digits, allowing at most one repeated colour.
    function pickColours(n as Number, rng as Rng) as Array<Number> {
        var out = [] as Array<Number>;
        var repeated = false;
        for (var i = 0; i < n; i++) {
            var c = CRAYONS[rng.pick(CRAYONS.size())];
            if (out.indexOf(c) >= 0) {
                if (repeated) {
                    var unused = [] as Array<Number>;
                    for (var k = 0; k < CRAYONS.size(); k++) {
                        if (out.indexOf(CRAYONS[k]) < 0) {
                            unused.add(CRAYONS[k]);
                        }
                    }
                    c = unused[rng.pick(unused.size())];
                } else {
                    repeated = true;
                }
            }
            out.add(c);
        }
        return out;
    }
}
