// Analog — Theme 10
// Clean circular analog clock face with crisp hands and optional date readout.
import QtQuick

Item {
    id: root

    property string accent:      "#C2C1FF"
    property string foreground:  "#E5E1E7"
    property string muted:       "#B4B2CE"
    property string shadowColor: "#000000"
    property int    shadowStyle: Text.Normal

    property string hour:      ""
    property string minute:    ""
    property string second:    ""
    property string ampm:      ""
    property string weekday:   ""
    property string date:      ""
    property string shortDate: ""

    property bool   showSeconds: true
    property bool   showDate:    true
    property bool   showWeekday: true
    property bool   is12h:       true
    property real   themeScale:  1.0
    property string fontFamily:  ""

    implicitWidth:  layout.implicitWidth * themeScale
    implicitHeight: layout.implicitHeight * themeScale

    readonly property real hNum: (Number(root.hour) || 0) % 12
    readonly property real mNum: Number(root.minute) || 0
    readonly property real sNum: Number(root.second) || 0

    readonly property real hourAngle:   (hNum + mNum / 60.0) * 30.0
    readonly property real minuteAngle: (mNum + sNum / 60.0) * 6.0
    readonly property real secondAngle: sNum * 6.0

    Row {
        id: layout
        anchors.centerIn: parent
        scale: root.themeScale
        spacing: 28

        // Analog dial
        Rectangle {
            id: dial
            width: 216
            height: 216
            radius: 108
            color: "transparent"
            border.width: 2
            border.color: root.muted

            // 12 hour tick marks
            Repeater {
                model: 12

                delegate: Item {
                    required property int index
                    width: dial.width
                    height: dial.height
                    rotation: index * 30

                    Rectangle {
                        anchors.horizontalCenter: parent.horizontalCenter
                        anchors.top: parent.top
                        anchors.topMargin: 8
                        width: index % 3 === 0 ? 3 : 1.5
                        height: index % 3 === 0 ? 12 : 7
                        radius: 1
                        color: index % 3 === 0 ? root.accent : root.muted
                        opacity: index % 3 === 0 ? 0.95 : 0.65
                    }
                }
            }

            // Hour hand
            Item {
                anchors.fill: parent
                rotation: root.hourAngle

                Rectangle {
                    width: 5
                    height: 54
                    radius: 2.5
                    color: root.foreground
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.verticalCenter
                    anchors.bottomMargin: -6
                }
            }

            // Minute hand
            Item {
                anchors.fill: parent
                rotation: root.minuteAngle

                Rectangle {
                    width: 3
                    height: 78
                    radius: 1.5
                    color: root.foreground
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.verticalCenter
                    anchors.bottomMargin: -8
                }
            }

            // Second hand
            Item {
                visible: root.showSeconds
                anchors.fill: parent
                rotation: root.secondAngle

                Rectangle {
                    width: 1.5
                    height: 88
                    radius: 0.75
                    color: root.accent
                    anchors.horizontalCenter: parent.horizontalCenter
                    anchors.bottom: parent.verticalCenter
                    anchors.bottomMargin: -14
                }
            }

            // Center pivot
            Rectangle {
                width: 10
                height: 10
                radius: 5
                anchors.centerIn: parent
                color: root.accent
            }
        }

        // Companion date & digital readout
        Column {
            visible: root.showWeekday || root.showDate || root.is12h
            anchors.verticalCenter: parent.verticalCenter
            spacing: 6

            Text {
                visible: root.showWeekday
                text: root.weekday
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 26
                font.weight: Font.Medium
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Text {
                visible: root.showDate
                text: root.shortDate
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 18
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Text {
                visible: root.is12h
                text: root.ampm
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 14
                font.letterSpacing: 2
                font.weight: Font.Bold
            }
        }
    }
}

