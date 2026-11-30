// Split — Theme 04
// Hour and minute separated into labelled columns with a compact details panel.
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
        spacing: 30

        Column {
            spacing: 0

            Text {
                text: "HOUR"
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 16
                font.letterSpacing: 3
            }

            Text {
                text: root.hour
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 120
                font.weight: Font.Light
                style: root.shadowStyle
                styleColor: root.shadowColor
            }
        }

        Column {
            spacing: 0

            Text {
                text: "MINUTE"
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 16
                font.letterSpacing: 3
            }

            Text {
                text: root.minute
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 120
                font.weight: Font.Light
                style: root.shadowStyle
                styleColor: root.shadowColor
            }
        }

        Column {
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 17
            spacing: 6

            Text {
                visible: root.showSeconds
                text: root.second
                color: root.accent
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 37
                font.weight: Font.Bold
            }

            Text {
                visible: root.is12h
                text: root.ampm
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 19
            }

            Text {
                visible: root.showDate
                text: root.shortDate
                color: root.muted
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 16
            }
        }
    }
}
