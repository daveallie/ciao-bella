import Toybox.Lang;

// Scrambles a seed so consecutive seeds don't produce overlapping LCG streams.
function mixSeed(x as Number) as Number {
    var v = x.toLong() & 0x7FFFFFFFl;
    v = v ^ (v >> 16);
    v = (v * 0x45d9f3bl) & 0x7FFFFFFFl;
    v = v ^ (v >> 16);
    v = (v * 0x45d9f3bl) & 0x7FFFFFFFl;
    return (v ^ (v >> 16)).toNumber();
}

function lcgStep(state as Number) as Number {
    return ((state.toLong() * 1103515245l + 12345l) & 0x7FFFFFFFl).toNumber();
}

class Rng {
    private var _state as Number;

    function initialize(seed as Number) {
        _state = seed & 0x7FFFFFFF;
    }

    function next() as Number {
        _state = lcgStep(_state);
        return _state;
    }

    function nextFloat() as Float {
        // Top 24 bits only: a 31-bit value can round up to 1.0 as a 32-bit float.
        return (next() >> 7) / 16777216.0;
    }

    function range(lo as Float, hi as Float) as Float {
        return lo + (hi - lo) * nextFloat();
    }

    function pick(n as Number) as Number {
        return (nextFloat() * n).toNumber();
    }
}
