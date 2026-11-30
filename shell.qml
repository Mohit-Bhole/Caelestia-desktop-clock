// Desktop Clock — Quickshell entry point
// Run clock:           qs -c desktop-clock
// Open settings GUI:   qs -c desktop-clock ipc call settings toggle
import Quickshell
import Quickshell.Io
import QtQuick
import "src"
import "src/core"

ShellRoot {
    id: root

    ThemeManager {
        id: themeManagerId
    }

    ConfigManager {
        id: configManagerId
        themeManager: themeManagerId
    }

    PaletteManager {
        id: paletteManagerId
        configManager: configManagerId
    }

    ClockModel {
        id: clockModelId
        timeFormat: configManagerId.timeFormat
    }

    ClockWindow {
        themeManager: themeManagerId
        configManager: configManagerId
        paletteManager: paletteManagerId
        clockModel: clockModelId
    }

    // Settings control centre — loaded on demand only, zero background overhead when closed.
    Loader {
        id: settingsLoader
        active: false
        sourceComponent: Component {
            SettingsWindow {
                visible: true
                themeManager:   themeManagerId
                configManager:  configManagerId
                paletteManager: paletteManagerId
                clockModel:     clockModelId

                onWindowClosed: settingsLoader.active = false
            }
        }
    }

    IpcHandler {
        target: "settings"

        function open(): void {
            if (!settingsLoader.active)
                settingsLoader.active = true
            else if (settingsLoader.item)
                settingsLoader.item.visible = true
        }

        function close(): void {
            settingsLoader.active = false
        }

        function toggle(): void {
            if (settingsLoader.active)
                settingsLoader.active = false
            else
                settingsLoader.active = true
        }
    }
}
