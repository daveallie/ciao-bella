import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

(:gallery)
class GalleryView extends WatchUi.WatchFace {
    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(BG_COLOR, BG_COLOR);
        dc.clear();
        var w = dc.getWidth();
        var h = dc.getHeight();
        var t = System.getClockTime();
        var seed = mixSeed((t.hour * 60 + t.min) * 60 + t.sec);

        var digits = clockStyle(w);
        digits.unit = w / 130.0;
        var rows = ["0123", "4567", "89:"];
        var n = Palette.CRAYONS.size();
        var ci = 0;
        for (var i = 0; i < rows.size(); i++) {
            var cols = [] as Array<Number>;
            for (var k = 0; k < 4; k++) {
                cols.add(Palette.CRAYONS[ci % n]);
                ci++;
            }
            drawCentred(dc, rows[i], w, h * (0.18 + 0.135 * i), digits, cols, mixSeed(seed + i));
        }

        var field = fieldStyle(w);
        field.unit = w / 180.0;
        drawCentred(dc, "7/12 78% -", w, h * 0.56, field, [Fields.CLASSIC_VALUE], mixSeed(seed + 5));

        var types = [Fields.DATE, Fields.BATTERY, Fields.STEPS, Fields.HEART_RATE, Fields.CALORIES];
        var icons = fieldStyle(w);
        icons.unit = w / 150.0;
        var cell = Glyphs.ICON_W * GlyphRenderer.ICON_SCALE * icons.unit;
        for (var row = 0; row < 2; row++) {
            var mode = row == 0 ? Config.CLASSIC : Config.PER_FIELD;
            for (var i = 0; i < types.size(); i++) {
                var x = w / 2.0 + (i - 2) * w * 0.14 - cell / 2.0;
                GlyphRenderer.drawIcon(dc, Fields.iconFor(types[i]), x, h * (0.68 + 0.12 * row), icons,
                    Fields.colors(types[i], mode)[0], new Rng(mixSeed(seed + 10 + i + 5 * row)));
            }
        }
    }

    private function drawCentred(dc as Graphics.Dc, text as String, w as Number, cy as Float,
            style as Style, colors as Array<Number>, seed as Number) as Void {
        var ink = GlyphRenderer.inkBounds(text, style);
        GlyphRenderer.drawText(dc, text, w / 2.0 - (ink[0] + ink[1]) / 2.0, cy, style, colors, new Rng(seed));
    }
}
