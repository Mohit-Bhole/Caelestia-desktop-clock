// Standalone Settings Control Centre entry point.
// Run with:  qs -p ~/.config/quickshell/desktop-clock/settings.qml
import Quickshell
import QtQuick
import "src"
import "src/core"

ShellRoot {
    id: root

    ThemeManager {
        id: themeManager
    }

    ConfigManager {
        id: configManager
        themeManager: themeManager
    }

    PaletteManager {
        id: paletteManager
        configManager: configManager
    }

    ClockModel {
        id: clockModel
        timeFormat: configManager.timeFormat
    }

    SettingsWindow {
        visible: true
        themeManager: themeManager
        configManager: configManager
        paletteManager: paletteManager
        clockModel: clockModel

        onWindowClosed: Qt.quit()
    }
}
