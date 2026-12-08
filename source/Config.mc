import Toybox.Application;
import Toybox.Lang;

module Config {
    const CLASSIC = 0;
    const PER_FIELD = 1;

    const DIGITAL = 0;
    const ANALOG = 1;

    const SLOT_KEYS = ["slotTopLeft", "slotTopRight", "slotBottomLeft", "slotBottomRight"];
    const SLOT_DEFAULTS = [Fields.DATE, Fields.BATTERY, Fields.STEPS, Fields.HEART_RATE];

    var slots as Array<Number> = [Fields.DATE, Fields.BATTERY, Fields.STEPS, Fields.HEART_RATE];
    var mode as Number = CLASSIC;
    var clockStyle as Number = DIGITAL;

    function slotType(raw as Number, slot as Number) as Number {
        if (raw == Fields.NONE || (raw >= Fields.DATE && raw <= Fields.CALORIES)) {
            return raw;
        }
        return SLOT_DEFAULTS[slot];
    }

    function colorMode(raw as Number) as Number {
        return raw == PER_FIELD ? PER_FIELD : CLASSIC;
    }

    function clockStyleFor(raw as Number) as Number {
        return raw == ANALOG ? ANALOG : DIGITAL;
    }

    function load() as Void {
        var s = [] as Array<Number>;
        for (var i = 0; i < SLOT_KEYS.size(); i++) {
            s.add(slotType(readNumber(SLOT_KEYS[i]), i));
        }
        slots = s;
        mode = colorMode(readNumber("colourMode"));
        clockStyle = clockStyleFor(readNumber("clockStyle"));
    }

    function readNumber(key as String) as Number {
        var v = Application.Properties.getValue(key);
        return v instanceof Number ? v : -1;
    }
}
