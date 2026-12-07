import Toybox.Graphics;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.WatchUi;

// Minimal analog face. Replace onUpdate's drawing with your own; keep the
// _sleeping gate on anything bright/animated so the always-on view stays
// burn-in safe. See the building-garmin-watchfaces skill for the full design.
class CiaoBellaView extends WatchUi.WatchFace {
    private var _sleeping as Boolean = false;

    function initialize() {
        WatchFace.initialize();
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(Graphics.COLOR_WHITE, Graphics.COLOR_BLACK);
        dc.clear();

        var cx = dc.getWidth() / 2;
        var cy = dc.getHeight() / 2;
        var r = (cx < cy ? cx : cy);
        var t = System.getClockTime();
        var hh = (t.hour % 12) + t.min / 60.0;

        drawHand(dc, cx, cy, (t.min / 60.0) * Math.PI * 2, r * 0.82, 3, Graphics.COLOR_WHITE);
        drawHand(dc, cx, cy, (hh / 12.0) * Math.PI * 2, r * 0.55, 4, Graphics.COLOR_WHITE);

        if (!_sleeping) {
            drawHand(dc, cx, cy, (t.sec / 60.0) * Math.PI * 2, r * 0.88, 2, Graphics.COLOR_RED);
        }
    }

    private function drawHand(dc as Graphics.Dc, cx as Number, cy as Number,
            angle as Float, len as Float, pen as Number, color as Number) as Void {
        dc.setColor(color, Graphics.COLOR_TRANSPARENT);
        dc.setPenWidth(pen);
        dc.drawLine(cx, cy, cx + len * Math.sin(angle), cy - len * Math.cos(angle));
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        WatchUi.requestUpdate();
    }
}
