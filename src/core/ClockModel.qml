// ClockModel.qml — Single SystemClock source and formatted time/date properties.
import QtQuick
import Quickshell

QtObject {
    id: root

    property string timeFormat: "12h"

    readonly property SystemClock clock: SystemClock {
        id: sysClock
        precision: SystemClock.Seconds
    }

    readonly property date now: clock.date
    readonly property string hourFormat: timeFormat === "24h" ? "HH" : "hh"
    readonly property string hour:       Qt.formatDateTime(clock.date, hourFormat)
    readonly property string minute:     Qt.formatDateTime(clock.date, "mm")
    readonly property string second:     Qt.formatDateTime(clock.date, "ss")
    readonly property string ampm:       Qt.formatDateTime(clock.date, "AP")
    readonly property string weekday:    Qt.formatDateTime(clock.date, "dddd")
    readonly property string date:       Qt.formatDateTime(clock.date, "dddd, d MMMM yyyy")
    readonly property string shortDate:  Qt.formatDateTime(clock.date, "d MMM yyyy")
}

