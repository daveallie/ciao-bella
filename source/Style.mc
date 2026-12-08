import Toybox.Lang;

class Style {
    var unit as Float = 1.0;
    var weight as Number = 1;
    var segLen as Float = 100.0;
    var tilt as Float = 0.0;
    var lift as Float = 0.0;
    var smoothPasses as Number = 0;
    var wobble as Float = 0.0;
    var sizeVar as Float = 0.0;
    var gap as Float = 0.0;

    function initialize() {}
}

function clockStyle(w as Number) as Style {
    var s = new Style();
    s.unit = w / 72.0;
    s.weight = (w / 48).toNumber();
    s.segLen = 2.5;
    s.tilt = 0.12;
    s.lift = 1.2;
    s.wobble = 0.7;
    s.smoothPasses = 1;
    s.sizeVar = 0.13;
    s.gap = 4.0;
    return s;
}

function fieldStyle(w as Number) as Style {
    var s = new Style();
    s.unit = w / 170.0;
    var weight = (w / 95).toNumber();
    s.weight = weight > 2 ? weight : 2;
    s.segLen = 3.5;
    s.tilt = 0.05;
    s.lift = 0.4;
    s.wobble = 0.45;
    s.smoothPasses = 1;
    s.sizeVar = 0.0;
    s.gap = 2.0;
    return s;
}

function lowPowerStyle(w as Number) as Style {
    var s = clockStyle(w);
    s.weight = (w / 78).toNumber();
    return s;
}

function numeralStyle(w as Number) as Style {
    var s = clockStyle(w);
    s.unit = w / 150.0;
    s.weight = (w / 70).toNumber();
    s.gap = 2.0;
    return s;
}

// Weight is set per hand or tick by the caller.
function handStyle(w as Number) as Style {
    var s = new Style();
    s.unit = w / 240.0;
    s.segLen = 10.0;
    s.wobble = 2.0;
    s.smoothPasses = 1;
    return s;
}
