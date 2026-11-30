// ClocksPage.qml — Main Clocks section: live spotlight preview, per-theme customisation,
// search & category filtering, preview background selector, and 13-theme gallery grid.
import QtQuick
import "../core"
import "../components"

Flickable {
    id: root

    required property var m3
    required property ThemeManager themeManager
    required property ConfigManager configManager
    required property PaletteManager paletteManager
    required property ClockModel clockModel

    property string previewThemeId: configManager.theme
    property bool   customiserExpanded: false
    property string searchQuery: ""
    property string selectedCategory: "All"

    contentWidth: width
    contentHeight: contentCol.implicitHeight + 32
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Connections {
        target: root.configManager
        function onConfigChanged() {
            if (!root.themeManager.isValidTheme(root.previewThemeId))
                root.previewThemeId = root.configManager.theme
        }
    }

    readonly property var previewInfo: themeManager.info(previewThemeId)
    readonly property bool isPreviewActive: previewThemeId === configManager.theme

    readonly property var filteredThemes: {
        var q = searchQuery.trim().toLowerCase()
        var cat = selectedCategory
        var out = []
        for (var i = 0; i < themeManager.themes.length; i++) {
            var t = themeManager.themes[i]
            if (cat !== "All" && t.category !== cat)
                continue
            if (q.length > 0) {
                var hay = (t.name + " " + t.subtitle + " " + t.description + " " + t.category).toLowerCase()
                if (hay.indexOf(q) === -1)
                    continue
            }
            out.push(t)
        }
        return out
    }

    Column {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 24
        spacing: 20

        // Page header + preview background switcher
        Item {
            width: parent.width
            height: Math.max(headerCol.implicitHeight, bgSeg.implicitHeight)

            Column {
                id: headerCol
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                width: parent.width - bgSeg.width - 16
                spacing: 4

                Text {
                    text: "Clocks"
                    color: root.m3.onSurface
                    font.pixelSize: 26
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Browse all " + root.themeManager.themes.length + " designs against your desktop wallpaper, preview live, and apply."
                    color: root.m3.onSurfaceVariant
                    font.pixelSize: 13
                    wrapMode: Text.WordWrap
                }
            }

            M3SegmentedButton {
                id: bgSeg
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                m3: root.m3
                currentValue: root.configManager.previewConfig.background
                options: [
                    { value: "wallpaper", label: "Wallpaper" },
                    { value: "gradient",  label: "Gradient" },
                    { value: "custom",    label: "Custom" }
                ]
                onSelected: function(v) { root.configManager.setValue("preview.background", v) }
            }
        }

        // Custom preview image input when "Custom" background is selected
        M3Card {
            visible: root.configManager.previewConfig.background === "custom"
            width: parent.width
            height: customBgRow.implicitHeight + 24
            m3: root.m3
            surfaceRole: "surfaceContainerLow"

            SettingsRow {
                id: customBgRow
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.margins: 14
                m3: root.m3
                icon: "image"
                title: "Custom preview wallpaper path"
                subtitle: "Local image file path used behind clock previews"

                M3TextField {
                    width: 280
                    m3: root.m3
                    text: root.configManager.previewConfig.custom_image
                    placeholder: "/path/to/wallpaper.png"
                    onCommitted: function(t) { root.configManager.setValue("preview.custom_image", t.trim()) }
                }
            }
        }

        // Spotlight live preview + per-theme customiser
        M3Card {
            width: parent.width
            height: spotlightCol.implicitHeight + 32
            m3: root.m3
            surfaceRole: "surfaceContainer"
            outlined: true

            Column {
                id: spotlightCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 14

                Row {
                    width: parent.width
                    spacing: 16

                    // Large live preview
                    Rectangle {
                        width: Math.min(350, parent.width * 0.45)
                        height: 176
                        radius: 16
                        color: root.m3.surfaceContainerLow
                        border.width: 1
                        border.color: root.m3.outlineVariant
                        clip: true

                        ClockPreview {
                            anchors.fill: parent
                            themeManager: root.themeManager
                            configManager: root.configManager
                            paletteManager: root.paletteManager
                            clockModel: root.clockModel
                            themeId: root.previewThemeId
                            maxScale: 0.68
                        }
                    }

                    // Theme details & actions
                    Column {
                        width: parent.width - Math.min(350, parent.width * 0.45) - 16
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Row {
                            spacing: 10

                            Text {
                                text: root.previewInfo.name
                                color: root.m3.onSurface
                                font.pixelSize: 20
                                font.weight: Font.DemiBold
                                anchors.verticalCenter: parent.verticalCenter
                            }

                            Rectangle {
                                anchors.verticalCenter: parent.verticalCenter
                                width: statusLabel.implicitWidth + 16
                                height: 24
                                radius: 12
                                color: root.isPreviewActive ? root.m3.primaryContainer : root.m3.secondaryContainer

                                Text {
                                    id: statusLabel
                                    anchors.centerIn: parent
                                    text: root.isPreviewActive ? "Active on Desktop" : "Previewing"
                                    color: root.isPreviewActive ? root.m3.onPrimaryContainer : root.m3.onSecondaryContainer
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }
                        }

                        Text {
                            width: parent.width
                            text: root.previewInfo.description
                            color: root.m3.onSurfaceVariant
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }

                        Row {
                            spacing: 10

                            M3Button {
                                m3: root.m3
                                icon: root.isPreviewActive ? "check" : "desktop_windows"
                                text: root.isPreviewActive ? "Currently Active" : "Apply to Desktop"
                                variant: root.isPreviewActive ? "tonal" : "filled"
                                enabled: !root.isPreviewActive
                                onClicked: root.configManager.setValue("general.theme", root.previewThemeId)
                            }

                            M3Button {
                                m3: root.m3
                                icon: root.customiserExpanded ? "expand_less" : "tune"
                                text: root.customiserExpanded ? "Hide Customise" : "Customise Theme"
                                variant: "outlined"
                                onClicked: root.customiserExpanded = !root.customiserExpanded
                            }
                        }
                    }
                }

                // Per-theme customisation drawer
                Rectangle {
                    visible: root.customiserExpanded
                    width: parent.width
                    height: customCol.implicitHeight + 24
                    radius: 16
                    color: root.m3.surfaceContainerLow
                    border.width: 1
                    border.color: root.m3.outlineVariant

                    Column {
                        id: customCol
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 14
                        spacing: 8

                        Item {
                            width: parent.width
                            height: 28

                            Text {
                                anchors.left: parent.left
                                anchors.verticalCenter: parent.verticalCenter
                                text: root.previewInfo.name + " Overrides"
                                color: root.m3.primary
                                font.pixelSize: 13
                                font.weight: Font.DemiBold
                            }

                            M3Button {
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                m3: root.m3
                                text: "Reset Overrides"
                                variant: "text"
                                onClicked: root.configManager.clearThemeOverrides(root.previewThemeId)
                            }
                        }

                        SettingsRow {
                            width: parent.width
                            m3: root.m3
                            title: "Show seconds"
                            subtitle: "Override seconds visibility for " + root.previewInfo.name

                            M3Switch {
                                m3: root.m3
                                checked: root.configManager.getThemeOverride(root.previewThemeId, "show_seconds", root.configManager.showSeconds)
                                onToggled: function(v) { root.configManager.setThemeOverride(root.previewThemeId, "show_seconds", v) }
                            }
                        }

                        SettingsRow {
                            visible: root.previewInfo.supportsDate
                            width: parent.width
                            m3: root.m3
                            title: "Show date"
                            subtitle: "Override date visibility for " + root.previewInfo.name

                            M3Switch {
                                m3: root.m3
                                checked: root.configManager.getThemeOverride(root.previewThemeId, "show_date", root.configManager.showDate)
                                onToggled: function(v) { root.configManager.setThemeOverride(root.previewThemeId, "show_date", v) }
                            }
                        }

                        SettingsRow {
                            visible: root.previewInfo.supportsWeekday
                            width: parent.width
                            m3: root.m3
                            title: "Show weekday"
                            subtitle: "Override weekday visibility for " + root.previewInfo.name

                            M3Switch {
                                m3: root.m3
                                checked: root.configManager.getThemeOverride(root.previewThemeId, "show_weekday", root.configManager.showWeekday)
                                onToggled: function(v) { root.configManager.setThemeOverride(root.previewThemeId, "show_weekday", v) }
                            }
                        }

                        SettingsRow {
                            width: parent.width
                            m3: root.m3
                            title: "Font family override"
                            subtitle: "Leave blank to use " + root.previewInfo.defaultFont

                            M3TextField {
                                width: 180
                                m3: root.m3
                                text: root.configManager.getThemeOverride(root.previewThemeId, "font_family", "")
                                placeholder: root.previewInfo.defaultFont
                                onCommitted: function(t) { root.configManager.setThemeOverride(root.previewThemeId, "font_family", t.trim()) }
                            }
                        }

                        ColorPicker {
                            width: parent.width
                            m3: root.m3
                            label: "Accent colour override"
                            value: root.configManager.getThemeOverride(root.previewThemeId, "accent", root.paletteManager.clockAccent)
                            onColorSelected: function(hex) { root.configManager.setThemeOverride(root.previewThemeId, "accent", hex) }
                        }

                        ColorPicker {
                            width: parent.width
                            m3: root.m3
                            label: "Primary text override"
                            value: root.configManager.getThemeOverride(root.previewThemeId, "foreground", root.paletteManager.clockForeground)
                            onColorSelected: function(hex) { root.configManager.setThemeOverride(root.previewThemeId, "foreground", hex) }
                        }
                    }
                }
            }
        }

        // Search & Category Filter Bar
        Row {
            width: parent.width
            spacing: 12

            M3TextField {
                width: 220
                m3: root.m3
                text: root.searchQuery
                placeholder: "Search themes..."
                onEdited: function(t) { root.searchQuery = t }
            }

            Flow {
                width: parent.width - 232
                spacing: 6
                anchors.verticalCenter: parent.verticalCenter

                Repeater {
                    model: root.themeManager.categories

                    delegate: M3Button {
                        required property string modelData
                        readonly property bool active: modelData === root.selectedCategory
                        m3: root.m3
                        text: modelData
                        variant: active ? "tonal" : "outlined"
                        onClicked: root.selectedCategory = modelData
                    }
                }
            }
        }

        // Responsive theme card grid
        Grid {
            id: themeGrid
            width: parent.width
            columns: width >= 880 ? 3 : (width >= 540 ? 2 : 1)
            spacing: 16

            readonly property real cardWidth: (width - (columns - 1) * spacing) / columns

            Repeater {
                model: root.filteredThemes

                delegate: ThemeCard {
                    required property var modelData
                    width: themeGrid.cardWidth
                    height: 224
                    m3: root.m3
                    themeManager: root.themeManager
                    configManager: root.configManager
                    paletteManager: root.paletteManager
                    clockModel: root.clockModel
                    themeInfo: modelData
                    isActive: modelData.id === root.configManager.theme
                    isPreviewed: modelData.id === root.previewThemeId

                    onPreviewRequested: function(id) { root.previewThemeId = id }
                    onApplyRequested: function(id) {
                        root.previewThemeId = id
                        root.configManager.setValue("general.theme", id)
                    }
                }
            }
        }

        Text {
            visible: root.filteredThemes.length === 0
            text: "No themes match \"" + root.searchQuery + "\"."
            color: root.m3.onSurfaceVariant
            font.pixelSize: 13
        }
    }
}
