import QtQuick
import QtQuick.Layouts

import qs.Core.Config
import qs.Session.Services
import qs.Shared.Components

ColumnLayout {
    id: content
    spacing: 0

    StyledText {
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        color: Constants.clock_color_subtext
        text: Qt.formatDateTime(ClockService.clock.date, "dddd")
    }

    StyledText {
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        color: Constants.clock_color_text
        text: Qt.formatDateTime(ClockService.clock.date, "yyyy-MM-dd HH:mm")
    }
}
