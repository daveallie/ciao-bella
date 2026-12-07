import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

// Screenshot builds (shot.jungle) swap in a tinted background so the face stands out from the bezel.
(:plainbg) const BG_COLOR = 0x000000;
(:debugbg) const BG_COLOR = 0x1E2A44;

class CiaoBellaView extends WatchUi.WatchFace {
    private var _sleeping as Boolean = false;
    private var _regen as Regenerator;

    function initialize() {
        WatchFace.initialize();
        _regen = new Regenerator(System.getTimer());
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(BG_COLOR, BG_COLOR);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var t = System.getClockTime();
        var seed = _regen.seedFor(t.hour * 60 + t.min);

        drawClock(dc, w, h, t, seed);
    }

    private function drawClock(dc as Graphics.Dc, w as Number, h as Number,
            t as System.ClockTime, seed as Number) as Void {
        var text = formatTime(t.hour, t.min, System.getDeviceSettings().is24Hour);
        var rng = new Rng(seed);
        var colors = [] as Array<Number>;
        var digits = text.length() - 1;
        for (var i = 0; i < digits; i++) {
            colors.add(Palette.PASTELS[rng.pick(Palette.PASTELS.size())]);
        }
        // drawText cycles colours per drawn glyph, so give the colon the first digit's colour.
        var cycled = [] as Array<Number>;
        var colonAt = text.find(":");
        var d = 0;
        for (var i = 0; i < text.length(); i++) {
            if (i == colonAt) {
                cycled.add(colors[0]);
            } else {
                cycled.add(colors[d]);
                d++;
            }
        }
        var style = clockStyle(w);
        var ink = GlyphRenderer.inkBounds(text, style);
        var x = w / 2.0 - (ink[0] + ink[1]) / 2.0;
        GlyphRenderer.drawText(dc, text, x, h / 2.0, style, cycled, rng);
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        _regen.bump();
        WatchUi.requestUpdate();
    }
}
