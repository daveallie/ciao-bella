import Toybox.Lang;

class Regenerator {
    private var _seed as Number;
    private var _minute as Number = -1;

    function initialize(seed as Number) {
        _seed = seed & 0x7FFFFFFF;
    }

    function seedFor(minuteOfDay as Number) as Number {
        if (minuteOfDay != _minute) {
            _seed = lcgStep(_seed);
            _minute = minuteOfDay;
        }
        return mixSeed(_seed);
    }

    function bump() as Void {
        _minute = -1;
    }
}
