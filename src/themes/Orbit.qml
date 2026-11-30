// Orbit — Theme 05
// Circular ring clock with offset weekday and date column.
import QtQuick

Item {
    id: root

    // ── Colour inputs ─────────────────────────────────────────────────────────
    property string accent:      "#C2C1FF"
    property string foreground:  "#E5E1E7"
    property string muted:       "#B4B2CE"
    property string shadowColor: "#000000"
    property int    shadowStyle: Text.Normal

    // ── Time / date inputs ────────────────────────────────────────────────────
    property string hour:      ""
    property string minute:    ""
    property string second:    ""
    property string ampm:      ""
    property string weekday:   ""
    property string date:      ""
    property string shortDate: ""

    // ── Behaviour & customisation inputs ──────────────────────────────────────
    property bool   showSeconds: true
    property bool   showDate:    true
    property bool   showWeekday: true
    property bool   is12h:       true
    property real   themeScale:  1.0
    property string fontFamily:  ""

    implicitWidth:  layout.implicitWidth * themeScale
    implicitHeight: layout.implicitHeight * themeScale

    Row {
        id: layout
        anchors.centerIn: parent
        scale: root.themeScale
        spacing: 40

        Rectangle {
            width: 230
            height: 230
            radius: 115
            color: "transparent"
            border.width: 3
            border.color: root.accent

            // Top dot marker
            Rectangle {
                width: 11
                height: 11
                radius: 6
                color: root.accent
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.top: parent.top
                anchors.topMargin: -5
            }

            Column {
                anchors.centerIn: parent
                spacing: 6

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    text: root.hour + ":" + root.minute
                    color: root.foreground
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 44
                    font.weight: Font.Light
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.showSeconds
                    text: root.second + " SEC"
                    color: root.accent
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 19
                    font.weight: Font.Bold
                }

                Text {
                    anchors.horizontalCenter: parent.horizontalCenter
                    visible: root.is12h
                    text: root.ampm
                    color: root.muted
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 15
                }
            }
        }

        Column {
            visible: root.showWeekday || root.showDate
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10

            Text {
                visible: root.showWeekday
                text: root.weekday
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 30
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Text {
                visible: root.showDate
                text: root.date
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 19
                style: root.shadowStyle
                styleColor: root.shadowColor
            }
        }
    }
}
