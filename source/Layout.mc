import Toybox.Lang;
import Toybox.Math;

module Layout {
    const SLOT_MAX_W = 0.36;
    const ICON_HALF_GAP = 0.04;
    const ANALOG_SLOT_R = 0.29;
    const ANALOG_SLOT_DY = 0.16;
    const ANALOG_SLOT_MAX_W = 0.27;
    const ICON_GAP = 7.0;

    // Icon, gap and value width in grid units of style.
    function fieldUnits(text as String, style as Style) as Float {
        return Glyphs.ICON_W * GlyphRenderer.ICON_SCALE + ICON_GAP + GlyphRenderer.measure(text, style) / style.unit;
    }

    // Slot order: top-left, top-right, bottom-left, bottom-right.
    function slotCenter(slot as Number, w as Number, h as Number, style as Number) as [Float, Float] {
        if (style == Config.ANALOG) {
            // Across from the 10:30 / 1:30 / 7:30 / 4:30 diagonals, pulled in vertically towards the middle.
            var d = (ANALOG_SLOT_R * w * Math.sin(Math.PI / 4)).toFloat();
            var dx = (slot % 2 == 0) ? -d : d;
            var dy = (slot < 2 ? -ANALOG_SLOT_DY : ANALOG_SLOT_DY) * h;
            return [w / 2.0 + dx, h / 2.0 + dy];
        }
        var x = (slot % 2 == 0) ? 0.30 * w : 0.70 * w;
        var y = (slot < 2) ? 0.24 * h : 0.76 * h;
        return [x, y];
    }

    function fitUnit(widthUnits as Float, baseUnit as Float, maxPx as Float) as Float {
        var fit = maxPx / widthUnits;
        return fit < baseUnit ? fit : baseUnit;
    }

    function sharedUnit(widthsUnits as Array<Float>, baseUnit as Float, maxPx as Float) as Float {
        var unit = baseUnit;
        for (var i = 0; i < widthsUnits.size(); i++) {
            var u = fitUnit(widthsUnits[i], baseUnit, maxPx);
            if (u < unit) {
                unit = u;
            }
        }
        return unit;
    }


    // Inner edge of a field whose widest value is maxW wide and centred on slotX.
    function innerEdge(slotX as Float, iconOnRight as Boolean, maxW as Float) as Float {
        return iconOnRight ? slotX + maxW / 2 : slotX - maxW / 2;
    }

    // Icons pinned halfGap either side of the centre line; values grow outward.
    // Returns [icon ink left, text left] in px.
    function anchoredParts(iconOnRight as Boolean, centreX as Float, halfGap as Float, iconW as Float,
            gap as Float, textW as Float) as [Float, Float] {
        if (iconOnRight) {
            var iconLeft = centreX - halfGap - iconW;
            return [iconLeft, iconLeft - gap - textW];
        }
        var left = centreX + halfGap;
        return [left, left + iconW + gap];
    }
}
