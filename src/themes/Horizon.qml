// Horizon — Theme 02
// Light-weight full time string with weekday header and short date footer.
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
        spacing: 3

        Text {
            visible: root.showWeekday
            text: root.weekday
            color: root.muted
            font.family: root.fontFamily !== "" ? root.fontFamily : font.family
            font.pixelSize: 25
            font.weight: Font.Medium
            style: root.shadowStyle
            styleColor: root.shadowColor
        }

        Row {
            spacing: 8

            Text {
                id: horizonTime
                text: root.hour + ":" + root.minute
                color: root.foreground
                font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                font.pixelSize: 116
                font.weight: Font.Light
                style: root.shadowStyle
                styleColor: root.shadowColor
            }

            Column {
                anchors.bottom: parent.bottom
                anchors.bottomMargin: 18
                spacing: 4

                Text {
                    visible: root.showSeconds
                    text: ":" + root.second
                    color: root.accent
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 31
                    font.weight: Font.Bold
                    style: root.shadowStyle
                    styleColor: root.shadowColor
                }

                Text {
                    visible: root.is12h
                    text: root.ampm
                    color: root.muted
                    font.family: root.fontFamily !== "" ? root.fontFamily : font.family
                    font.pixelSize: 19
                }
            }
        }

        Text {
            visible: root.showDate
            text: root.shortDate
            color: root.muted
            font.family: root.fontFamily !== "" ? root.fontFamily : font.family
            font.pixelSize: 20
            style: root.shadowStyle
            styleColor: root.shadowColor
        }
    }
}
