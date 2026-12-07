import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;

module GlyphRenderer {
    const ICON_SCALE = 1.4;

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

    // Left/right edge of the drawn strokes in px from x, ignoring wobble; centre on this, not measure().
    function inkBounds(text as String, style as Style) as [Float, Float] {
        var chars = text.toCharArray();
        var cell = 0.0;
        var left = null;
        var right = 0.0;
        for (var i = 0; i < chars.size(); i++) {
            var c = chars[i];
            var lo = null;
            var hi = 0.0;
            if (c == ':') {
                lo = 2.0;
                hi = 2.0;
            } else {
                var s = Glyphs.strokes(c);
                if (s != null) {
                    for (var j = 0; j < s.size(); j++) {
                        for (var k = 0; k < s[j].size(); k += 2) {
                            var gx = s[j][k].toFloat();
                            if (lo == null || gx < lo) {
                                lo = gx;
                            }
                            if (gx > hi) {
                                hi = gx;
                            }
                        }
                    }
                }
            }
            if (lo != null) {
                if (left == null) {
                    left = cell + lo;
                }
                right = cell + hi;
            }
            cell += Glyphs.advance(c) + style.gap;
        }
        if (left == null) {
            return [0.0, 0.0];
        }
        return [left * style.unit, right * style.unit];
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
                        var tilt = rng.range(-style.tilt, style.tilt);
                        var lift = rng.range(-style.lift, style.lift);
                        drawStrokes(dc, s, cx, cy, Glyphs.GLYPH_W, Glyphs.GLYPH_H, sf, tilt, lift, style, color, rng);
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
        var iconStyle = new Style();
        iconStyle.unit = style.unit * ICON_SCALE;
        iconStyle.weight = style.weight;
        iconStyle.segLen = style.segLen;
        iconStyle.wobble = style.wobble * 0.4;
        iconStyle.smoothPasses = 0;
        iconStyle.grain = style.grain;
        drawStrokes(dc, Glyphs.icon(id), x, cy, Glyphs.ICON_W, Glyphs.ICON_H, 1.0, 0.0, 0.0, iconStyle, color, rng);
    }

    function prepare(dc as Dc, style as Style) as Void {
        if (dc has :setAntiAlias) {
            dc.setAntiAlias(true);
        }
        dc.setPenWidth(style.weight);
    }

    function drawColon(dc as Dc, x as Float, cy as Float, style as Style, color as Number, rng as Rng) as Void {
        var r = style.weight * 0.9;
        if (r < style.unit * 0.5) {
            r = style.unit * 0.5;
        }
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var dx = 2.0;
        for (var i = 0; i < 2; i++) {
            var gx = dx + rng.range(-style.wobble, style.wobble) * 0.5;
            var gy = (i == 0 ? -3.0 : 3.0) + rng.range(-style.wobble, style.wobble) * 0.5;
            dc.fillCircle(x + gx * style.unit, cy + gy * style.unit, r);
        }
    }

    // Inserts evenly spaced nodes so no segment is longer than maxLen grid units.
    function subdivide(pts as Array<Float>, maxLen as Float) as Array<Float> {
        var out = [pts[0], pts[1]] as Array<Float>;
        for (var k = 2; k < pts.size(); k += 2) {
            var x0 = pts[k - 2];
            var y0 = pts[k - 1];
            var dx = pts[k] - x0;
            var dy = pts[k + 1] - y0;
            var n = Math.ceil(Math.sqrt(dx * dx + dy * dy) / maxLen).toNumber();
            for (var i = 1; i < n; i++) {
                var t = i.toFloat() / n;
                out.add(x0 + dx * t);
                out.add(y0 + dy * t);
            }
            out.add(pts[k]);
            out.add(pts[k + 1]);
        }
        return out;
    }

    // One smoothing pass: each interior node moves `amount` of the way to its neighbours' midpoint.
    function relax(pts as Array<Float>, amount as Float) as Array<Float> {
        var out = [] as Array<Float>;
        out.addAll(pts);
        for (var k = 2; k < pts.size() - 2; k += 2) {
            out[k] = pts[k] + amount * ((pts[k - 2] + pts[k + 2]) / 2.0 - pts[k]);
            out[k + 1] = pts[k + 1] + amount * ((pts[k - 1] + pts[k + 3]) / 2.0 - pts[k + 1]);
        }
        return out;
    }

    // Fixed noise in [0,1): texture reads this instead of the Rng, which is too slow per speck.
    const NOISE = [0.452, 0.560, 0.924, 0.466, 0.508, 0.587, 0.185, 0.512, 0.630, 0.793, 0.094, 0.303, 0.091, 0.810, 0.693, 0.042, 0.982, 0.965, 0.654, 0.616, 0.157, 0.015, 0.528, 0.060, 0.190, 0.242, 0.030, 0.464, 0.441, 0.842, 0.519, 0.640, 0.500, 0.662, 0.457, 0.278, 0.998, 0.996, 0.840, 0.708, 0.315, 0.230, 0.289, 0.070, 0.766, 0.400, 0.847, 0.387, 0.958, 0.847, 0.001, 0.210, 0.910, 0.470, 0.980, 0.397, 0.073, 0.629, 0.779, 0.270, 0.087];

    // Crayon texture for one segment as flat [x, y, kind] triples: kind 0 = speck just outside
    // the line edge (ragged edge), kind 1 = hole inside the line (paper showing through).
    function grain(x0 as Float, y0 as Float, x1 as Float, y1 as Float, weight as Number,
            density as Float, rng as Rng) as Array<Float or Number> {
        var dx = x1 - x0;
        var dy = y1 - y0;
        var len = Math.sqrt(dx * dx + dy * dy);
        var out = [] as Array<Float or Number>;
        if (len == 0) {
            return out;
        }
        var nx = -dy / len;
        var ny = dx / len;
        var half = weight / 2.0;
        var edges = Math.round(len * density).toNumber();
        var holes = Math.round(len * density * 0.6).toNumber();
        var n = NOISE.size();
        var j = rng.pick(n);
        for (var i = 0; i < edges + holes; i++) {
            var t = NOISE[j % n];
            var r = NOISE[(j + 7) % n];
            j += 3;
            var off = 0.0;
            if (i < edges) {
                off = (half + r) * (i % 2 == 0 ? 1 : -1);
            } else {
                off = (r - 0.5) * 0.6 * weight;
            }
            out.add(x0 + dx * t + nx * off);
            out.add(y0 + dy * t + ny * off);
            out.add(i < edges ? 0 : 1);
        }
        return out;
    }

    // Scale, tilt and lift are about the cell centre so a glyph stays roughly in place on cy.
    function drawStrokes(dc as Dc, strokes as Array<Array<Number>>, x as Float, cy as Float,
            cellW as Number, cellH as Number, sf as Float, tilt as Float, lift as Float,
            style as Style, color as Number, rng as Rng) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        var hw = cellW / 2.0;
        var hh = cellH / 2.0;
        var cosA = Math.cos(tilt);
        var sinA = Math.sin(tilt);
        var r = style.weight / 2.0;
        // Nodes shared by strokes (split at sharp corners) must wobble together or the corner gaps.
        var offsets = {} as Dictionary<Number, [Float, Float]>;
        // Texture gets its own stream so toggling it never changes the glyph shapes.
        var grainRng = new Rng(rng.next());
        for (var j = 0; j < strokes.size(); j++) {
            var nodes = strokes[j];
            var grid = [] as Array<Float>;
            for (var k = 0; k < nodes.size(); k++) {
                grid.add(nodes[k].toFloat());
            }
            grid = subdivide(grid, style.segLen);
            var pts = [] as Array<Float>;
            for (var k = 0; k < grid.size(); k += 2) {
                var key = (grid[k] * 10).toNumber() * 1000 + (grid[k + 1] * 10).toNumber();
                var off = offsets[key];
                if (off == null) {
                    off = [rng.range(-style.wobble, style.wobble), rng.range(-style.wobble, style.wobble)];
                    offsets[key] = off;
                }
                var gx = (grid[k] - hw) * sf + off[0];
                var gy = (grid[k + 1] - hh) * sf + off[1];
                pts.add(x + (hw + gx * cosA - gy * sinA) * style.unit);
                pts.add(cy + (gx * sinA + gy * cosA + lift) * style.unit);
            }
            for (var p = 0; p < style.smoothPasses; p++) {
                pts = relax(pts, 0.5);
            }
            if (style.grain > 0.0) {
                for (var k = 2; k < pts.size(); k += 2) {
                    dc.drawLine(pts[k - 2], pts[k - 1], pts[k], pts[k + 1]);
                }
                // drawPoint uses the pen width, so texture specks need a 1px pen.
                dc.setPenWidth(1);
                for (var k = 2; k < pts.size(); k += 2) {
                    var g = grain(pts[k - 2], pts[k - 1], pts[k], pts[k + 1], style.weight, style.grain, grainRng);
                    for (var q = 0; q < g.size(); q += 3) {
                        dc.setColor(g[q + 2] == 0 ? color : Graphics.COLOR_BLACK, Graphics.COLOR_TRANSPARENT);
                        dc.drawPoint(g[q], g[q + 1]);
                    }
                }
                dc.setColor(color, Graphics.COLOR_TRANSPARENT);
                dc.setPenWidth(style.weight);
                if (r > 1.5) {
                    dc.fillCircle(pts[0], pts[1], r);
                    dc.fillCircle(pts[pts.size() - 2], pts[pts.size() - 1], r);
                }
                continue;
            }
            for (var k = 0; k < pts.size(); k += 2) {
                if (k > 0) {
                    dc.drawLine(pts[k - 2], pts[k - 1], pts[k], pts[k + 1]);
                }
                // Round caps only: mid-stroke joins draw slightly proud of the line and read as beads.
                if (r > 1.5 && (k == 0 || k == pts.size() - 2)) {
                    dc.fillCircle(pts[k], pts[k + 1], r);
                }
            }
        }
    }
}
