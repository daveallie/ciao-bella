import Toybox.Lang;

class Style {
    var unit as Float = 1.0;
    var weight as Number = 1;
    var dot as Float = 0.0;
    var wobble as Float = 0.0;
    var sizeVar as Float = 0.0;
    var gap as Float = 0.0;

    function initialize() {}
}

function clockStyle(w as Number) as Style {
    var s = new Style();
    s.unit = w / 72.0;
    s.weight = (w / 65).toNumber();
    s.dot = w / 90.0;
    s.wobble = 0.9;
    s.sizeVar = 0.13;
    s.gap = 4.0;
    return s;
}

function fieldStyle(w as Number) as Style {
    var s = new Style();
    s.unit = w / 200.0;
    var weight = (w / 180).toNumber();
    s.weight = weight > 2 ? weight : 2;
    s.dot = w / 260.0;
    s.wobble = 0.5;
    s.sizeVar = 0.0;
    s.gap = 3.0;
    return s;
}

function lowPowerStyle(w as Number) as Style {
    var s = clockStyle(w);
    s.weight = 2;
    s.dot = 0.0;
    return s;
}
