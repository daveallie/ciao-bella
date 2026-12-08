import Toybox.Graphics;
import Toybox.Lang;
import Toybox.System;
import Toybox.WatchUi;

const BG_COLOR = 0x000000;

// live.jungle redraws every second so the variation can be watched in the simulator.
(:minutely)
function regenKey(t as System.ClockTime) as Number {
    return t.hour * 60 + t.min;
}

(:secondly)
function regenKey(t as System.ClockTime) as Number {
    return (t.hour * 60 + t.min) * 60 + t.sec;
}

// MIP screens are always on with no burn-in risk, so they keep the full face when the wrist is down.
function useLowPowerLook(sleeping as Boolean, burnInProtection as Boolean) as Boolean {
    return sleeping && burnInProtection;
}

class CiaoBellaView extends WatchUi.WatchFace {
    private var _sleeping as Boolean = false;
    private var _burnIn as Boolean = false;
    private var _regen as Regenerator;

    function initialize() {
        WatchFace.initialize();
        var ds = System.getDeviceSettings();
        _burnIn = (ds has :requiresBurnInProtection) && ds.requiresBurnInProtection;
        _regen = new Regenerator(System.getTimer());
    }

    function onUpdate(dc as Graphics.Dc) as Void {
        dc.setColor(BG_COLOR, BG_COLOR);
        dc.clear();

        var w = dc.getWidth();
        var h = dc.getHeight();
        var t = System.getClockTime();
        var seed = _regen.seedFor(regenKey(t));

        drawClock(dc, w, h, t, seed);
        if (!lowPower()) {
            var snap = Fields.readSnapshot();
            var unit = slotUnit(w);
            for (var slot = 0; slot < Config.slots.size(); slot++) {
                var type = Config.slots[slot];
                if (type != Fields.NONE) {
                    drawSlot(dc, w, h, slot, type, snap, seed, unit);
                }
            }
        }
    }

    private const ICON_GAP = 7.0;

    private function slotUnits(text as String, style as Style) as Float {
        return Glyphs.ICON_W * GlyphRenderer.ICON_SCALE + ICON_GAP + GlyphRenderer.measure(text, style) / style.unit;
    }

    // One size for all slots, fitted to each configured field's widest value, so corners match and never jump.
    private function slotUnit(w as Number) as Float {
        var style = fieldStyle(w);
        var widths = [] as Array<Float>;
        for (var i = 0; i < Config.slots.size(); i++) {
            if (Config.slots[i] != Fields.NONE) {
                widths.add(slotUnits(Fields.widest(Config.slots[i]), style));
            }
        }
        var maxW = Config.clockStyle == Config.ANALOG ? Layout.ANALOG_SLOT_MAX_W : Layout.SLOT_MAX_W;
        return Layout.sharedUnit(widths, style.unit, maxW * w);
    }

    private function drawSlot(dc as Graphics.Dc, w as Number, h as Number, slot as Number,
            type as Number, snap as Dictionary, seed as Number, unit as Float) as Void {
        var text = Fields.format(type, snap);
        var style = fieldStyle(w);
        style.unit = unit;
        var icon = Fields.iconFor(type);
        var iconInk = Glyphs.iconInk(icon);
        var iconScale = GlyphRenderer.ICON_SCALE * unit;
        var textInk = GlyphRenderer.inkBounds(text, style);
        var c = Layout.slotCenter(slot, w, h, Config.clockStyle);
        // Left-hand slots put the icon after the value, so icons always face the centre.
        var iconOnRight = slot % 2 == 0;
        var anchor = w / 2.0;
        var halfGap = Layout.ICON_HALF_GAP * w;
        if (Config.clockStyle == Config.ANALOG) {
            // Pinned at the widest value's inner edge so the icon stays put as the value changes.
            anchor = Layout.innerEdge(c[0], iconOnRight, slotUnits(Fields.widest(type), style) * unit);
            halfGap = 0.0;
        }
        var parts = Layout.anchoredParts(iconOnRight, anchor, halfGap,
            (iconInk[1] - iconInk[0]) * iconScale, ICON_GAP * unit, textInk[1] - textInk[0]);
        var colors = Fields.colors(type, Config.mode);
        // Offset seed per slot so slots wobble independently of the clock and each other.
        var rng = new Rng(mixSeed(seed + 7919 * (slot + 1)));
        GlyphRenderer.drawIcon(dc, icon, parts[0] - iconInk[0] * iconScale, c[1], style, colors[0], rng);
        GlyphRenderer.drawText(dc, text, parts[1] - textInk[0], c[1], style, [colors[1]], rng);
    }

    private function drawClock(dc as Graphics.Dc, w as Number, h as Number,
            t as System.ClockTime, seed as Number) as Void {
        var text = formatTime(t.hour, t.min, System.getDeviceSettings().is24Hour);
        var rng = new Rng(seed);
        var colors = Palette.pickColours(text.length() - 1, rng);
        var colon = Palette.unusedColour(colors, rng);
        // drawText takes one colour per drawn glyph, in order; the colon gets its own unused crayon.
        var cycled = [] as Array<Number>;
        var colonAt = text.find(":");
        var d = 0;
        for (var i = 0; i < text.length(); i++) {
            var c = colon;
            if (i != colonAt) {
                c = colors[d];
                d++;
            }
            cycled.add(lowPower() ? Palette.dim(c, 0.5) : c);
        }
        var style = lowPower() ? lowPowerStyle(w) : clockStyle(w);
        var ink = GlyphRenderer.inkBounds(text, style);
        var x = w / 2.0 - (ink[0] + ink[1]) / 2.0;
        GlyphRenderer.drawText(dc, text, x, h / 2.0, style, cycled, rng);
    }

    private function lowPower() as Boolean {
        return useLowPowerLook(_sleeping, _burnIn);
    }

    function onEnterSleep() as Void {
        _sleeping = true;
        WatchUi.requestUpdate();
    }

    function onExitSleep() as Void {
        _sleeping = false;
        _regen.bump();
        WatchUi.requestUpdate();
    }
}
