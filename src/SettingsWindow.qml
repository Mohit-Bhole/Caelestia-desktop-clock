// SettingsWindow.qml — Material Design 3 Control Centre FloatingWindow.
import QtQuick
import Quickshell
import "./core"
import "./components"
import "./settings"

FloatingWindow {
    id: win

    required property ThemeManager themeManager
    required property ConfigManager configManager
    required property PaletteManager paletteManager
    required property ClockModel clockModel

    signal windowClosed()

    title: "Desktop Clock — Settings"
    implicitWidth: 1060
    implicitHeight: 700
    minimumSize: Qt.size(820, 540)
    color: paletteManager.m3.surface

    property string currentPage: "clocks"
    property bool resetDialogOpen: false

    onVisibleChanged: {
        if (!visible)
            win.windowClosed()
    }

    readonly property var m3: paletteManager.m3

    Row {
        anchors.fill: parent

        SettingsSidebar {
            height: parent.height
            m3: win.m3
            themeManager: win.themeManager
            configManager: win.configManager
            paletteManager: win.paletteManager
            currentPage: win.currentPage
            onNavigate: function(page) { win.currentPage = page }
        }

        // Main content area
        Item {
            width: parent.width - 248
            height: parent.height
            clip: true

            ClocksPage {
                anchors.fill: parent
                visible: win.currentPage === "clocks"
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 140 } }

                m3: win.m3
                themeManager: win.themeManager
                configManager: win.configManager
                paletteManager: win.paletteManager
                clockModel: win.clockModel
            }

            GeneralPage {
                anchors.fill: parent
                visible: win.currentPage === "general"
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 140 } }

                m3: win.m3
                themeManager: win.themeManager
                configManager: win.configManager
            }

            AppearancePage {
                anchors.fill: parent
                visible: win.currentPage === "appearance"
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 140 } }

                m3: win.m3
                configManager: win.configManager
            }

            ColorsPage {
                anchors.fill: parent
                visible: win.currentPage === "colors"
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 140 } }

                m3: win.m3
                configManager: win.configManager
                paletteManager: win.paletteManager
            }

            AdvancedPage {
                anchors.fill: parent
                visible: win.currentPage === "advanced"
                opacity: visible ? 1.0 : 0.0
                Behavior on opacity { NumberAnimation { duration: 140 } }

                m3: win.m3
                configManager: win.configManager
                paletteManager: win.paletteManager
                onResetRequested: win.resetDialogOpen = true
            }
        }
    }

    M3Dialog {
        m3: win.m3
        open: win.resetDialogOpen
        title: "Reset all settings?"
        message: "This will restore the default theme, position, colours, and appearance settings, and clear per-theme overrides."
        confirmText: "Reset"
        cancelText: "Cancel"
        destructive: true
        onCancelled: win.resetDialogOpen = false
        onConfirmed: {
            win.resetDialogOpen = false
            win.configManager.resetToDefaults()
        }
    }
}
