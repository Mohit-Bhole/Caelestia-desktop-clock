// ColorPicker.qml — Visual HSV colour picker with HEX validation and live swatch.
import QtQuick
import "../utils"

Item {
    id: root

    required property var m3
    property string label: "Colour"
    property string value: "#C2C1FF"
    property bool expanded: false
    signal colorSelected(string hexColor)

    property real hue: 0
    property real sat: 0.5
    property real val: 1.0
    property bool hexInvalid: false
    property string draftText: value

    onValueChanged: {
        if (ColorUtils.isValidHex(value)) {
            var norm = ColorUtils.normalizeHex(value)
            var hsv = ColorUtils.hexToHsv(norm)
            hue = hsv.h
            sat = hsv.s
            val = hsv.v
            draftText = norm
            hexInvalid = false
        }
    }

    Component.onCompleted: {
        if (ColorUtils.isValidHex(value)) {
            var hsv = ColorUtils.hexToHsv(value)
            hue = hsv.h
            sat = hsv.s
            val = hsv.v
            draftText = ColorUtils.normalizeHex(value)
        }
    }

    implicitWidth: parent ? parent.width : 360
    implicitHeight: mainCol.implicitHeight

    Column {
        id: mainCol
        width: parent.width
        spacing: 10

        // Header row: swatch + label + HEX field + expand toggle
        Row {
            width: parent.width
            spacing: 12

            Rectangle {
                width: 34
                height: 34
                radius: 10
                anchors.verticalCenter: parent.verticalCenter
                color: ColorUtils.isValidHex(root.value) ? root.value : "#000000"
                border.width: 1
                border.color: root.m3.outline

                MouseArea {
                    anchors.fill: parent
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.expanded = !root.expanded
                }
            }

            Text {
                width: Math.max(80, parent.width - 34 - hexField.width - pickBtn.width - 36)
                anchors.verticalCenter: parent.verticalCenter
                text: root.label
                color: root.m3.onSurface
                font.pixelSize: 14
                font.weight: Font.Medium
                elide: Text.ElideRight
            }

            M3TextField {
                id: hexField
                m3: root.m3
                width: 118
                text: root.draftText
                placeholder: "#RRGGBB"
                invalid: root.hexInvalid
                errorText: "Invalid HEX"
                onEdited: function(t) {
                    root.draftText = t
                    if (ColorUtils.isValidHex(t)) {
                        root.hexInvalid = false
                        var norm = ColorUtils.normalizeHex(t)
                        var hsv = ColorUtils.hexToHsv(norm)
                        root.hue = hsv.h
                        root.sat = hsv.s
                        root.val = hsv.v
                        root.colorSelected(norm)
                    } else {
                        root.hexInvalid = true
                    }
                }
            }

            M3Button {
                id: pickBtn
                m3: root.m3
                icon: root.expanded ? "expand_less" : "palette"
                text: root.expanded ? "Hide" : "Pick"
                variant: "tonal"
                onClicked: root.expanded = !root.expanded
            }
        }

        // Expandable visual HSV picker
        Rectangle {
            visible: root.expanded
            width: parent.width
            height: 170
            radius: 14
            color: root.m3.surfaceContainerLow
            border.width: 1
            border.color: root.m3.outlineVariant

            Row {
                anchors.fill: parent
                anchors.margins: 12
                spacing: 12

                // Saturation / Value square
                Item {
                    id: svBox
                    width: parent.width - 36
                    height: parent.height

                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        color: ColorUtils.hsvToHex(root.hue, 1, 1)
                    }

                    // White -> Transparent horizontal saturation gradient
                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        gradient: Gradient {
                            orientation: Gradient.Horizontal
                            GradientStop { position: 0.0; color: "#FFFFFFFF" }
                            GradientStop { position: 1.0; color: "#00FFFFFF" }
                        }
                    }

                    // Transparent -> Black vertical value gradient
                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        gradient: Gradient {
                            orientation: Gradient.Vertical
                            GradientStop { position: 0.0; color: "#00000000" }
                            GradientStop { position: 1.0; color: "#FF000000" }
                        }
                    }

                    // Reticle
                    Rectangle {
                        width: 14
                        height: 14
                        radius: 7
                        x: root.sat * parent.width - 7
                        y: (1 - root.val) * parent.height - 7
                        color: "transparent"
                        border.width: 2
                        border.color: "#FFFFFF"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.CrossCursor
                        function updateSV(mx, my) {
                            root.sat = Math.max(0, Math.min(1, mx / width))
                            root.val = Math.max(0, Math.min(1, 1 - (my / height)))
                            var hex = ColorUtils.hsvToHex(root.hue, root.sat, root.val)
                            root.draftText = hex
                            root.hexInvalid = false
                            root.colorSelected(hex)
                        }
                        onPressed: function(m) { updateSV(m.x, m.y) }
                        onPositionChanged: function(m) { if (pressed) updateSV(m.x, m.y) }
                    }
                }

                // Hue bar
                Item {
                    width: 22
                    height: parent.height

                    Rectangle {
                        anchors.fill: parent
                        radius: 8
                        gradient: Gradient {
                            orientation: Gradient.Vertical
                            GradientStop { position: 0.00; color: "#FF0000" }
                            GradientStop { position: 0.17; color: "#FFFF00" }
                            GradientStop { position: 0.33; color: "#00FF00" }
                            GradientStop { position: 0.50; color: "#00FFFF" }
                            GradientStop { position: 0.67; color: "#0000FF" }
                            GradientStop { position: 0.83; color: "#FF00FF" }
                            GradientStop { position: 1.00; color: "#FF0000" }
                        }
                    }

                    Rectangle {
                        width: parent.width + 4
                        height: 6
                        radius: 3
                        x: -2
                        y: Math.max(0, Math.min(parent.height - 6, root.hue * parent.height - 3))
                        color: "#FFFFFF"
                        border.width: 1
                        border.color: "#000000"
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        function updateHue(my) {
                            root.hue = Math.max(0, Math.min(1, my / height))
                            var hex = ColorUtils.hsvToHex(root.hue, root.sat, root.val)
                            root.draftText = hex
                            root.hexInvalid = false
                            root.colorSelected(hex)
                        }
                        onPressed: function(m) { updateHue(m.y) }
                        onPositionChanged: function(m) { if (pressed) updateHue(m.y) }
                    }
                }
            }
        }
    }
}

