import Toybox.Graphics;
import Toybox.Lang;

module GlyphRenderer {
    function measure(text as String, style as Style) as Float {
        var chars = text.toCharArray();
        var units = 0.0;
        for (var i = 0; i < chars.size(); i++) {
            units += Glyphs.advance(chars[i]);
            if (i > 0) {
                units += style.gap;
            }
        }
        return units * style.unit;
    }

    function drawText(dc as Dc, text as String, x as Float, cy as Float, style as Style,
            colors as Array<Number>, rng as Rng) as Void {
        prepare(dc, style);
        var chars = text.toCharArray();
        var cx = x;
        var drawn = 0;
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i];
            if (c != ' ') {
                var color = colors[drawn % colors.size()];
                if (c == ':') {
                    drawColon(dc, cx, cy, style, color, rng);
                } else {
                    var s = Glyphs.strokes(c);
                    if (s != null) {
                        var sf = 1.0 + rng.range(-style.sizeVar, style.sizeVar);
                        drawStrokes(dc, s, cx, cy, Glyphs.GLYPH_W, Glyphs.GLYPH_H, sf, style, color, rng);
                    }
                }
                drawn++;
            }
            cx += (Glyphs.advance(c) + style.gap) * style.unit;
        }
    }

    function drawIcon(dc as Dc, id as Number, x as Float, cy as Float, style as Style,
            color as Number, rng as Rng) as Void {
        prepare(dc, style);
        drawStrokes(dc, Glyphs.icon(id), x, cy, Glyphs.ICON_W, Glyphs.ICON_H, 1.0, style, color, rng);
    }

    function prepare(dc as Dc, style as Style) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setPenWidth(style.weight);
    }

    function drawColon(dc as Dc, x as Float, cy as Float, style as Style, color as Number, rng as Rng) as Void {
        var r = style.dot * 1.4;
        if (r < style.weight) {
            r = style.weight.toFloat();
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var dx = 2.0;
        for (var i = 0; i < 2; i++) {
            var gx = dx + rng.range(-style.wobble, style.wobble) * 0.5;
            var gy = (i == 0 ? -3.0 : 3.0) + rng.range(-style.wobble, style.wobble) * 0.5;
            dc.fillCircle(x + gx * style.unit, cy + gy * style.unit, r);
        }
    }

    // Scales around the cell centre so varied sizes stay vertically centred on cy.
    function drawStrokes(dc as Dc, strokes as Array<Array<Number>>, x as Float, cy as Float,
            cellW as Number, cellH as Number, sf as Float, style as Style, color as Number, rng as Rng) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var hw = cellW / 2.0;
        var hh = cellH / 2.0;
        var r = style.dot;
        if (r < style.weight / 2.0) {
            r = style.weight / 2.0;
        }
        for (var j = 0; j < strokes.size(); j++) {
            var pts = strokes[j];
            var px = 0.0;
            var py = 0.0;
            for (var k = 0; k < pts.size(); k += 2) {
                var gx = hw + (pts[k] - hw) * sf + rng.range(-style.wobble, style.wobble);
                var gy = (pts[k + 1] - hh) * sf + rng.range(-style.wobble, style.wobble);
                var nx = x + gx * style.unit;
                var ny = cy + gy * style.unit;
                if (k > 0) {
                    dc.drawLine(px, py, nx, ny);
                }
                dc.fillCircle(nx, ny, r);
                px = nx;
                py = ny;
            }
        }
    }
}
