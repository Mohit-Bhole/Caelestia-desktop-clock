// ClockWindow.qml — Lightweight transparent Wayland layer-shell desktop clock.
import Quickshell
import Quickshell.Wayland
import QtQuick
import "core"
import "components"
import "utils"

PanelWindow {
    id: root

    required property ThemeManager themeManager
    required property ConfigManager configManager
    required property PaletteManager paletteManager
    required property ClockModel clockModel

    WlrLayershell.namespace: "desktop-clock"

    readonly property string activeAnchor: configManager.anchor
    readonly property bool anchorLeft:   activeAnchor.indexOf("left") !== -1
    readonly property bool anchorRight:  activeAnchor.indexOf("right") !== -1
    readonly property bool anchorTop:    activeAnchor.indexOf("top") !== -1
    readonly property bool anchorBottom: activeAnchor.indexOf("bottom") !== -1

    anchors {
        left:   root.anchorLeft
        right:  root.anchorRight
        top:    root.anchorTop
        bottom: root.anchorBottom
    }

    margins {
        left:   root.anchorLeft   ? root.configManager.marginX : 0
        right:  root.anchorRight  ? root.configManager.marginX : 0
        top:    root.anchorTop    ? root.configManager.marginY : 0
        bottom: root.anchorBottom ? root.configManager.marginY : 0
    }

    readonly property int panelPadX: configManager.panelConfig.enabled ? 28 : 8
    readonly property int panelPadY: configManager.panelConfig.enabled ? 20 : 8

    implicitWidth:  Math.max(120, (themeLoader.item ? themeLoader.item.implicitWidth : 400) + panelPadX * 2)
    implicitHeight: Math.max(80,  (themeLoader.item ? themeLoader.item.implicitHeight : 200) + panelPadY * 2)

    color: "transparent"
    aboveWindows: false
    exclusionMode: ExclusionMode.Ignore
    focusable: false

    readonly property string themeId: configManager.theme
    readonly property var themeColors: paletteManager.resolveForTheme(themeId)
    readonly property bool showSecondsVal: configManager.getThemeOverride(themeId, "show_seconds", configManager.showSeconds)
    readonly property bool showDateVal:    configManager.getThemeOverride(themeId, "show_date", configManager.showDate)
    readonly property bool showWeekdayVal: configManager.getThemeOverride(themeId, "show_weekday", configManager.showWeekday)
    readonly property string fontVal:      configManager.getThemeOverride(themeId, "font_family", configManager.fontFamily)

    // Optional rounded backdrop panel
    ClockPanel {
        anchors.fill: parent
        panelEnabled: root.configManager.panelConfig.enabled
        panelOpacity: root.configManager.panelConfig.opacity
        panelRadius:  root.configManager.panelConfig.radius
        panelBorder:  root.configManager.panelConfig.border
        surfaceColor: root.paletteManager.m3.surfaceContainerHigh
        borderColor:  root.paletteManager.m3.outlineVariant
    }

    // Active theme loader — only the selected theme is instantiated
    Loader {
        id: themeLoader
        anchors.centerIn: parent
        source: root.themeManager.sourceUrlFor(root.themeId)

        onLoaded: syncBindings()

        function syncBindings() {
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
            item.themeScale  = Qt.binding(function() { return root.configManager.scale })
            item.fontFamily  = Qt.binding(function() { return root.fontVal })
        }
    }
}
