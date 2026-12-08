import Toybox.Lang;
import Toybox.Math;

// Angles are radians clockwise from 12 o'clock, matching drawStrokes' tilt on a y-down screen.
module Analog {
    const NUMERAL_HOURS = [0, 3, 6, 9];
    const NUMERALS = ["12", "3", "6", "9"];
    const TICK_GREY = 0x808080;
    // Tick radii in handStyle units.
    const TICK_INNER = 101;
    const TICK_OUTER = 111;

    function tickWeight(w as Number) as Number {
        var tw = (w / 90).toNumber();
        return tw > 2 ? tw : 2;
    }

    function handAngles(hour24 as Number, minute as Number) as [Float, Float] {
        var hour = ((hour24 % 12) + minute / 60.0) * Math.PI / 6;
        return [hour.toFloat(), (minute * Math.PI / 30).toFloat()];
    }

    function hourAngle(h as Number) as Float {
        return (h * Math.PI / 6).toFloat();
    }

    function dialPoint(angle as Float, radius as Float, cx as Float, cy as Float) as [Float, Float] {
        return [cx + radius * Math.sin(angle), cy - radius * Math.cos(angle)];
    }

    // A stroke pointing at 12 in a 2*outer square cell centred on the pivot; rotate it with tilt.
    function radialStroke(inner as Number, outer as Number) as Array<Array<Number>> {
        return [[outer, outer - inner, outer, 0]];
    }

    // Barbs are separate strokes ending on the tip, so smoothing can't round the point off.
    function arrowStroke(inner as Number, outer as Number, barb as Number) as Array<Array<Number>> {
        return [
            [outer, outer - inner, outer, 0],
            [outer - barb, barb, outer, 0],
            [outer + barb, barb, outer, 0]
        ];
    }

    // Four numeral colours, then hour hand, minute hand and centre dot, each unused so far.
    function dialColours(rng as Rng) as Array<Number> {
        var out = Palette.pickColours(NUMERALS.size(), rng);
        for (var i = 0; i < 3; i++) {
            out.add(Palette.unusedColour(out, rng));
        }
        return out;
    }
}
