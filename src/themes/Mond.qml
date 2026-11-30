// Mond Minimal — Theme 01
// Large stacked hour/minute with accent seconds and muted date.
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

    Column {
        id: layout
        anchors.centerIn: parent
        scale: root.themeScale
        spacing: -12

        Text {
            text: root.hour
            color: root.accent
            font.family: root.fontFamily !== "" ? root.fontFamily : font.family
            font.pixelSize: 116
            font.weight: Font.Bold
            style: root.shadowStyle
            styleColor: root.shadowColor
        }

        Row {
            spacing: 12

            Text {
                text: root.minute
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 116
                font.weight: Font.Bold
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Column {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 16
                spacing: 5

                Text {
                    visible: root.showSeconds
                    text: root.second + " SEC"
                    color: root.accent
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 22
                    font.weight: Font.Bold
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Text {
                    visible: root.is12h
                    text: root.ampm
                    color: root.muted
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 20
                    font.weight: Font.Bold
                }
            }
        }

        Text {
            visible: root.showDate
            text: root.date
            color: root.muted
            font.family: root.fontFamily !== "" ? root.fontFamily : font.family
            font.pixelSize: 19
            font.weight: Font.Medium
            style: root.shadowStyle
            styleColor: root.shadowColor
        }
    }
}
