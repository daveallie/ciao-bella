import Toybox.Lang;

module Glyphs {
    const GLYPH_W = 10;
    const GLYPH_H = 16;
    const ICON_W = 12;
    const ICON_H = 10;

    const ICON_CALENDAR = 0;
    const ICON_BATTERY = 1;
    const ICON_SHOE = 2;
    const ICON_HEART = 3;
    const ICON_FLAME = 4;

    function strokes(c as Char) as Array<Array<Number>> or Null {
        switch (c) {
            case '0': return [[5,0, 9,2, 10,6, 10,10, 9,14, 5,16, 1,14, 0,10, 0,6, 1,2, 5,0]];
            case '1': return [[2,4, 6,0], [6,0, 6,16]];
            case '2': return [[0,4, 3,0, 7,0, 10,3, 9,7, 0,16], [0,16, 10,16]];
            case '3': return [[0,2, 5,0, 9,2, 9,6, 4,8], [4,8, 10,11, 9,15, 4,16, 0,14]];
            case '4': return [[7,16, 7,0], [7,0, 0,11], [0,11, 10,11]];
            case '5': return [[9,0, 1,0], [1,0, 0,7], [0,7, 5,6, 10,9, 9,15, 4,16, 0,14]];
            case '6': return [[8,0, 3,3, 0,10, 2,15, 6,16, 10,13, 9,9, 5,8, 0,10]];
            case '7': return [[0,0, 10,0], [10,0, 3,16]];
            case '8': return [[5,8, 1,5, 2,1, 5,0, 8,1, 9,5, 5,8, 0,12, 2,16, 8,16, 10,12, 5,8]];
            case '9': return [[10,6, 5,8, 1,6, 1,2, 5,0, 9,2, 10,6, 8,12, 3,16]];
            case '/': return [[7,2, 1,14]];
            case '-': return [[1,8, 7,8]];
            case '%': return [[9,1, 1,15], [2,1, 4,3, 2,5, 0,3, 2,1], [8,11, 10,13, 8,15, 6,13, 8,11]];
        }
        return null;
    }

    function advance(c as Char) as Number {
        switch (c) {
            case ':': return 4;
            case '/': return 8;
            case '-': return 8;
            case ' ': return 2;
        }
        return GLYPH_W;
    }

    function icon(id as Number) as Array<Array<Number>> {
        switch (id) {
            case ICON_CALENDAR:
                return [[0,1, 12,1, 12,10, 0,10, 0,1], [0,4, 12,4], [3,0, 3,2], [9,0, 9,2]];
            case ICON_BATTERY:
                return [[5,2, 11,2, 11,10, 5,10, 5,2], [7,2, 7,0, 9,0, 9,2], [7,5, 9,5], [7,7, 9,7]];
            case ICON_SHOE:
                return [[0,2, 0,9, 12,9, 12,7, 8,6, 6,3, 4,2, 0,2], [3,4, 5,4]];
            case ICON_HEART:
                return [[6,10, 0,4, 0,2, 2,0, 4,0, 6,2, 8,0, 10,0, 12,2, 12,4, 6,10]];
            case ICON_FLAME:
                return [[6,0, 9,4, 10,7, 8,10, 4,10, 2,7, 3,4, 5,6, 6,0]];
        }
        return [];
    }

    // Left/right x of an icon's drawn strokes, in grid units.
    function iconInk(id as Number) as [Number, Number] {
        var s = icon(id);
        var lo = ICON_W;
        var hi = 0;
        for (var j = 0; j < s.size(); j++) {
            for (var k = 0; k < s[j].size(); k += 2) {
                if (s[j][k] < lo) {
                    lo = s[j][k];
                }
                if (s[j][k] > hi) {
                    hi = s[j][k];
                }
            }
        }
        return [lo, hi];
    }
}
