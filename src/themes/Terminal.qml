// Terminal — Theme 06
// Monospace type with a header label and prompt-styled date line.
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
        spacing: 12

        Text {
            text: "SYSTEM.TIME // LOCAL"
            color: root.accent
            font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
            font.pixelSize: 18
            font.letterSpacing: 2
        }

        Text {
            text: root.hour + ":" + root.minute
                + (root.showSeconds ? ":" + root.second : "")
                + (root.is12h ? " " + root.ampm : "")

            color: root.foreground
            font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
            font.pixelSize: 78
            font.weight: Font.Medium
            style: root.shadowStyle
            styleColor: root.shadowColor
        }

        Text {
            visible: root.showDate
            text: "> " + root.date
            color: root.muted
            font.family: root.fontFamily !== "" ? root.fontFamily : "monospace"
            font.pixelSize: 18
        }
    }
}
