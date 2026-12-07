import Toybox.Lang;

module Layout {
    const SLOT_MAX_W = 0.32;

    // Slot order: top-left, top-right, bottom-left, bottom-right.
    function slotCenter(slot as Number, w as Number, h as Number) as [Float, Float] {
        var x = (slot % 2 == 0) ? 0.30 * w : 0.70 * w;
        var y = (slot < 2) ? 0.23 * h : 0.77 * h;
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
}
