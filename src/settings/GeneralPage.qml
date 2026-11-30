// GeneralPage.qml — Time format, visibility toggles, and default theme selection.
import QtQuick
import "../core"
import "../components"

Flickable {
    id: root

    required property var m3
    required property ThemeManager themeManager
    required property ConfigManager configManager

    contentWidth: width
    contentHeight: contentCol.implicitHeight + 32
    clip: true
    boundsBehavior: Flickable.StopAtBounds

    Column {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 24
        spacing: 18

        Column {
            width: parent.width
            spacing: 4

            Text {
                text: "General"
                color: root.m3.onSurface
                font.pixelSize: 26
                font.weight: Font.DemiBold
            }

            Text {
                text: "Configure time formatting, visible elements, and active theme."
                color: root.m3.onSurfaceVariant
                font.pixelSize: 13
            }
        }

        // Time & Display card
        M3Card {
            width: parent.width
            height: timeCol.implicitHeight + 28
            m3: root.m3

            Column {
                id: timeCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 8

                Text {
                    text: "Time & Elements"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "schedule"
                    title: "Time format"
                    subtitle: "Switch between 12-hour (AM/PM) and 24-hour clock"

                    M3SegmentedButton {
                        m3: root.m3
                        currentValue: root.configManager.timeFormat
                        options: [
                            { value: "12h", label: "12-hour" },
                            { value: "24h", label: "24-hour" }
                        ]
                        onSelected: function(v) { root.configManager.setValue("general.time_format", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "timer"
                    title: "Show seconds"
                    subtitle: "Display live seconds on the desktop clock"

                    M3Switch {
                        m3: root.m3
                        checked: root.configManager.showSeconds
                        onToggled: function(v) { root.configManager.setValue("general.show_seconds", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "calendar_today"
                    title: "Show date"
                    subtitle: "Display the calendar date line"

                    M3Switch {
                        m3: root.m3
                        checked: root.configManager.showDate
                        onToggled: function(v) { root.configManager.setValue("general.show_date", v) }
                    }
                }

                SettingsRow {
                    width: parent.width
                    m3: root.m3
                    icon: "date_range"
                    title: "Show weekday"
                    subtitle: "Display the day of the week on themes with a weekday header"

                    M3Switch {
                        m3: root.m3
                        checked: root.configManager.showWeekday
                        onToggled: function(v) { root.configManager.setValue("general.show_weekday", v) }
                    }
                }
            }
        }

        // Active Theme quick selector
        M3Card {
            width: parent.width
            height: themeCol.implicitHeight + 28
            m3: root.m3

            Column {
                id: themeCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 12

                Text {
                    text: "Active Clock Theme"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Flow {
                    width: parent.width
                    spacing: 8

                    Repeater {
                        model: root.themeManager.themes

                        delegate: M3Button {
                            required property var modelData
                            readonly property bool active: modelData.id === root.configManager.theme
                            m3: root.m3
                            text: modelData.name
                            icon: active ? "check" : ""
                            variant: active ? "filled" : "outlined"
                            onClicked: root.configManager.setValue("general.theme", modelData.id)
                        }
                    }
                }
            }
        }

        // Startup & Hyprland note
        M3Card {
            width: parent.width
            height: startupCol.implicitHeight + 28
            m3: root.m3
            surfaceRole: "surfaceContainerLow"

            Column {
                id: startupCol
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.margins: 16
                spacing: 6

                Text {
                    text: "Hyprland & Launch Commands"
                    color: root.m3.primary
                    font.pixelSize: 13
                    font.weight: Font.DemiBold
                }

                Text {
                    width: parent.width
                    text: "Start the desktop clock with:  qs -c desktop-clock\nToggle this control centre via IPC:  qs -c desktop-clock ipc call settings toggle"
                    color: root.m3.onSurfaceVariant
                    font.family: "monospace"
                    font.pixelSize: 12
                    wrapMode: Text.WordWrap
                }
            }
        }
    }
}
