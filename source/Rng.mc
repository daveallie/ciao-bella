import Toybox.Lang;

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
        return next() / 2147483648.0;
    }

    function range(lo as Float, hi as Float) as Float {
        return lo + (hi - lo) * nextFloat();
    }

    function pick(n as Number) as Number {
        return (nextFloat() * n).toNumber();
    }
}
