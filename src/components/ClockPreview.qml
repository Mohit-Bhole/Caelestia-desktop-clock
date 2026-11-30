// ClockPreview.qml — Live scaled preview of any clock theme against the real desktop
// wallpaper (or configurable fallback gradient / custom image).
import QtQuick
import "../core"
import "../utils"

Item {
    id: root

    required property ThemeManager themeManager
    required property ConfigManager configManager
    required property PaletteManager paletteManager
    required property ClockModel clockModel
    property string themeId: "mond"
    property real maxScale: 0.55

    clip: true

    readonly property var themeColors: paletteManager.resolveForTheme(themeId)
    readonly property bool showSecondsVal: configManager.getThemeOverride(themeId, "show_seconds", configManager.showSeconds)
    readonly property bool showDateVal:    configManager.getThemeOverride(themeId, "show_date", configManager.showDate)
    readonly property bool showWeekdayVal: configManager.getThemeOverride(themeId, "show_weekday", configManager.showWeekday)
    readonly property string fontVal:      configManager.getThemeOverride(themeId, "font_family", configManager.fontFamily)

    readonly property string bgMode: configManager.previewConfig.background || "wallpaper"
    readonly property string resolvedImagePath: {
        if (bgMode === "custom" && configManager.previewConfig.custom_image)
            return configManager.previewConfig.custom_image
        if (bgMode === "wallpaper" && paletteManager.desktopWallpaperPath)
            return paletteManager.desktopWallpaperPath
        return ""
    }
    readonly property string resolvedImageSource: {
        if (!resolvedImagePath)
            return ""
        return resolvedImagePath.indexOf("://") !== -1 ? resolvedImagePath : ("file://" + resolvedImagePath)
    }

    // Fallback Material Design 3 tonal gradient when no wallpaper is active or gradient mode is chosen
    Rectangle {
        anchors.fill: parent
        visible: !previewWallpaper.visible
        gradient: Gradient {
            orientation: Gradient.Vertical
            GradientStop { position: 0.0; color: root.paletteManager.m3.surfaceContainerHigh }
            GradientStop { position: 0.55; color: root.paletteManager.m3.surfaceContainer }
            GradientStop { position: 1.0; color: root.paletteManager.m3.primaryContainer }
        }
    }

    // Real desktop wallpaper background
    Image {
        id: previewWallpaper
        anchors.fill: parent
        source: root.resolvedImageSource
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        cache: true
        smooth: true
        visible: root.resolvedImageSource !== "" && status === Image.Ready
    }

    // Subtle tonal scrim for text legibility over bright wallpapers (preserves wallpaper visibility)
    Rectangle {
        anchors.fill: parent
        visible: previewWallpaper.visible
        color: "#000000"
        opacity: 0.20
    }

    // Optional panel preview when enabled in Appearance
    ClockPanel {
        anchors.centerIn: previewHost
        width: previewHost.width * previewHost.scale + 24
        height: previewHost.height * previewHost.scale + 18
        panelEnabled: root.configManager.panelConfig.enabled
        panelOpacity: root.configManager.panelConfig.opacity
        panelRadius:  Math.min(20, root.configManager.panelConfig.radius * 0.65)
        panelBorder:  root.configManager.panelConfig.border
        surfaceColor: root.paletteManager.m3.surfaceContainerHigh
        borderColor:  root.paletteManager.m3.outlineVariant
    }

    Item {
        id: previewHost
        anchors.centerIn: parent
        width: loader.item ? loader.item.implicitWidth : 100
        height: loader.item ? loader.item.implicitHeight : 60
        scale: {
            if (!loader.item || loader.item.implicitWidth <= 0 || loader.item.implicitHeight <= 0)
                return 0.4
            var sx = (root.width - 24) / loader.item.implicitWidth
            var sy = (root.height - 20) / loader.item.implicitHeight
            return Math.max(0.15, Math.min(sx, sy, root.maxScale))
        }

        Loader {
            id: loader
            anchors.centerIn: parent
            source: root.themeManager.sourceUrlFor(root.themeId)

            onLoaded: syncProps()

            function syncProps() {
                if (!item)
                    return
                item.accent      = Qt.binding(function() { return root.themeColors.accent })
                item.foreground  = Qt.binding(function() { return root.themeColors.foreground })
                item.muted       = Qt.binding(function() { return root.themeColors.muted })
                item.shadowColor = Qt.binding(function() {
                    return ColorUtils.withAlpha(root.themeColors.shadow, root.configManager.shadowConfig.opacity).toString()
                })
                item.shadowStyle = Qt.binding(function() {
                    return root.configManager.shadowConfig.enabled ? Text.Raised : Text.Normal
                })
                item.hour        = Qt.binding(function() { return root.clockModel.hour })
                item.minute      = Qt.binding(function() { return root.clockModel.minute })
                item.second      = Qt.binding(function() { return root.clockModel.second })
                item.ampm        = Qt.binding(function() { return root.clockModel.ampm })
                item.weekday     = Qt.binding(function() { return root.clockModel.weekday })
                item.date        = Qt.binding(function() { return root.clockModel.date })
                item.shortDate   = Qt.binding(function() { return root.clockModel.shortDate })
                item.showSeconds = Qt.binding(function() { return root.showSecondsVal })
                item.showDate    = Qt.binding(function() { return root.showDateVal })
                item.showWeekday = Qt.binding(function() { return root.showWeekdayVal })
                item.is12h       = Qt.binding(function() { return root.configManager.timeFormat !== "24h" })
                item.themeScale  = 1.0
                item.fontFamily  = Qt.binding(function() { return root.fontVal })
            }
        }
    }
}
