// ColorUtils.qml — Pure colour conversion, validation, and contrast helpers.
pragma Singleton
import QtQuick

QtObject {
    function isValidHex(value) {
        if (typeof value !== "string")
            return false
        return /^#?([0-9A-Fa-f]{6}|[0-9A-Fa-f]{8})$/.test(value.trim())
    }

    function normalizeHex(value, fallback) {
        if (typeof value !== "string")
            return fallback || "#000000"
        var s = value.trim()
        if (!isValidHex(s))
            return fallback || "#000000"
        return s.startsWith("#") ? s.toUpperCase() : "#" + s.toUpperCase()
    }

    function hexToRgb(hex) {
        var h = normalizeHex(hex, "#000000").slice(1)
        if (h.length === 8)
            h = h.slice(2)
        return {
            r: parseInt(h.slice(0, 2), 16),
            g: parseInt(h.slice(2, 4), 16),
            b: parseInt(h.slice(4, 6), 16)
        }
    }

    function withAlpha(hex, alpha) {
        var rgb = hexToRgb(hex)
        var a = Math.max(0, Math.min(1, Number(alpha)))
        return Qt.rgba(rgb.r / 255, rgb.g / 255, rgb.b / 255, a)
    }

    function hexToHsv(hex) {
        var rgb = hexToRgb(hex)
        var r = rgb.r / 255
        var g = rgb.g / 255
        var b = rgb.b / 255
        var max = Math.max(r, g, b)
        var min = Math.min(r, g, b)
        var d = max - min
        var h = 0
        var s = max === 0 ? 0 : d / max
        var v = max

        if (d !== 0) {
            if (max === r)
                h = ((g - b) / d + (g < b ? 6 : 0)) / 6
            else if (max === g)
                h = ((b - r) / d + 2) / 6
            else
                h = ((r - g) / d + 4) / 6
        }
        return { h: h, s: s, v: v }
    }

    function hsvToHex(h, s, v) {
        var i = Math.floor(h * 6)
        var f = h * 6 - i
        var p = v * (1 - s)
        var q = v * (1 - f * s)
        var t = v * (1 - (1 - f) * s)
        var r = 0, g = 0, b = 0

        switch (i % 6) {
        case 0: r = v; g = t; b = p; break
        case 1: r = q; g = v; b = p; break
        case 2: r = p; g = v; b = t; break
        case 3: r = p; g = q; b = v; break
        case 4: r = t; g = p; b = v; break
        case 5: r = v; g = p; b = q; break
        }

        function toHex(x) {
            var n = Math.max(0, Math.min(255, Math.round(x * 255)))
            var str = n.toString(16).toUpperCase()
            return str.length === 1 ? "0" + str : str
        }

        return "#" + toHex(r) + toHex(g) + toHex(b)
    }
}

