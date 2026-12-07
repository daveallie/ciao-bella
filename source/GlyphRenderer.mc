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

    // Moves each node along its local normal by offsets[i] px.
    function offsetPath(pts as Array<Float>, offsets as Array<Float>) as Array<Float> {
        var n = pts.size() / 2;
        var out = [] as Array<Float>;
        for (var i = 0; i < n; i++) {
            var a = i > 0 ? i - 1 : i;
            var b = i < n - 1 ? i + 1 : i;
            var dx = pts[2 * b] - pts[2 * a];
            var dy = pts[2 * b + 1] - pts[2 * a + 1];
            var len = Math.sqrt(dx * dx + dy * dy);
            if (len == 0) {
                len = 1.0;
            }
            out.add(pts[2 * i] - dy / len * offsets[i]);
            out.add(pts[2 * i + 1] + dx / len * offsets[i]);
        }
        return out;
    }

    // Fixed noise in [0,1), read smoothly so variation drifts along a stroke instead of speckling.
    const NOISE = [0.452, 0.560, 0.924, 0.466, 0.508, 0.587, 0.185, 0.512, 0.630, 0.793, 0.094, 0.303, 0.091, 0.810, 0.693, 0.042, 0.982, 0.965, 0.654, 0.616, 0.157, 0.015, 0.528, 0.060, 0.190, 0.242, 0.030, 0.464, 0.441, 0.842, 0.519, 0.640, 0.500, 0.662, 0.457, 0.278, 0.998];

    function smoothNoise(t as Float) as Float {
        var n = NOISE.size();
        var i = t.toNumber();
        var f = t - i;
        return NOISE[i % n] * (1 - f) + NOISE[(i + 1) % n] * f;
    }

    // Crayon look: several thinner opaque passes that wander across the stroke width, each
    // drifting more and less saturated along its length, like wax laid down unevenly.
    function drawLayered(dc as Dc, pts as Array<Float>, style as Style, color as Number, rng as Rng) as Void {
        var n = pts.size() / 2;
        var pens = [0.6, 0.5, 0.5];
        for (var p = 0; p < style.passes && p < pens.size(); p++) {
            var pen = (style.weight * pens[p] + 0.5).toNumber();
            pen = pen < 2 ? 2 : pen;
            dc.setPenWidth(pen);
            var start = rng.pick(NOISE.size()) + 0.0;
            var offsets = [] as Array<Float>;
            for (var i = 0; i < n; i++) {
                offsets.add((smoothNoise(start + i * 0.6) - 0.5) * 1.0 * style.weight);
            }
            var path = offsetPath(pts, offsets);
            var satStart = rng.pick(NOISE.size()) + 0.0;
            for (var i = 1; i < n; i++) {
                var sat = (smoothNoise(satStart + i * 0.45) - 0.5) * 2 * style.satDrift;
                dc.setColor(Palette.saturate(color, sat), Graphics.COLOR_TRANSPARENT);
                dc.drawLine(path[2 * i - 2], path[2 * i - 1], path[2 * i], path[2 * i + 1]);
            }
            dc.fillCircle(path[0], path[1], pen / 2.0);
            dc.fillCircle(path[2 * n - 2], path[2 * n - 1], pen / 2.0);
        }
        dc.setPenWidth(style.weight);
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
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
            if (style.passes > 0) {
                drawLayered(dc, pts, style, color, grainRng);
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
