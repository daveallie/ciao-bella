import Toybox.Lang;

function formatTime(hour24 as Number, minute as Number, is24 as Boolean) as String {
    if (is24) {
        return hour24.format("%02d") + ":" + minute.format("%02d");
    }
    var h = hour24 % 12;
    if (h == 0) {
        h = 12;
    }
    return h.toString() + ":" + minute.format("%02d");
}
