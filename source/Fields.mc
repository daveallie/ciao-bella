import Toybox.Activity;
import Toybox.ActivityMonitor;
import Toybox.Lang;
import Toybox.Math;
import Toybox.System;
import Toybox.Time;
import Toybox.Time.Gregorian;

module Fields {
    const NONE = -2;
    const DATE = 0;
    const BATTERY = 1;
    const STEPS = 2;
    const HEART_RATE = 3;
    const CALORIES = 4;

    const CLASSIC_ICON = 0xFF4040;
    const CLASSIC_VALUE = 0xFFFFFF;

    function format(type as Number, snap as Dictionary) as String {
        switch (type) {
            case DATE:
                return snap[:day].toString() + "/" + snap[:month].toString();
            case BATTERY:
                var b = snap[:battery];
                return (b == null ? 0 : Math.round(b).toNumber()).toString() + "%";
            case STEPS:
                return orZero(snap[:steps]);
            case CALORIES:
                return orZero(snap[:calories]);
            case HEART_RATE:
                var hr = snap[:hr];
                return hr == null ? "-" : hr.toString();
        }
        return "";
    }

    // Widest realistic value per field, so every slot can share one size that never jumps.
    function widest(type as Number) as String {
        switch (type) {
            case DATE: return "28/12";
            case BATTERY: return "100%";
            case STEPS: return "99999";
            case HEART_RATE: return "188";
        }
        return "9999";
    }

    function orZero(v) as String {
        return v == null ? "0" : v.toString();
    }

    function iconFor(type as Number) as Number {
        switch (type) {
            case DATE: return Glyphs.ICON_CALENDAR;
            case BATTERY: return Glyphs.ICON_BATTERY;
            case STEPS: return Glyphs.ICON_SHOE;
            case HEART_RATE: return Glyphs.ICON_HEART;
        }
        return Glyphs.ICON_FLAME;
    }

    function colors(type as Number, mode as Number) as [Number, Number] {
        if (mode != Config.PER_FIELD) {
            return [CLASSIC_ICON, CLASSIC_VALUE];
        }
        var c = Palette.ORANGE;
        switch (type) {
            case DATE: c = Palette.YELLOW; break;
            case BATTERY: c = Palette.LIGHT_BLUE; break;
            case STEPS: c = Palette.GREEN; break;
            case HEART_RATE: c = Palette.RED; break;
        }
        return [c, c];
    }

    function pickHeartRate(current as Number or Null, history as Number or Null) as Number or Null {
        if (current != null) {
            return current;
        }
        if (history != null && history != ActivityMonitor.INVALID_HR_SAMPLE) {
            return history;
        }
        return null;
    }

    function readSnapshot() as Dictionary {
        var today = Gregorian.info(Time.now(), Time.FORMAT_SHORT);
        var snap = {:day=>today.day, :month=>today.month, :battery=>null, :steps=>null, :calories=>null, :hr=>null};
        var stats = System.getSystemStats();
        if (stats != null) {
            snap[:battery] = stats.battery;
        }
        var info = ActivityMonitor.getInfo();
        if (info != null) {
            snap[:steps] = info.steps;
            snap[:calories] = info.calories;
        }
        var current = null;
        var act = Activity.getActivityInfo();
        if (act != null) {
            current = act.currentHeartRate;
        }
        var history = null;
        if (ActivityMonitor has :getHeartRateHistory) {
            var it = ActivityMonitor.getHeartRateHistory(1, true);
            var sample = it != null ? it.next() : null;
            if (sample != null) {
                history = sample.heartRate;
            }
        }
        snap[:hr] = pickHeartRate(current, history);
        return snap;
    }
}
