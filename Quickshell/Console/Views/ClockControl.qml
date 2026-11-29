import QtQuick
import QtQuick.Layouts

import qs.Core.Configurations
import qs.Core.Components
import qs.Session.Services

ColumnLayout {
    id: content
    spacing: 0

    StyledText {
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        color: Constants.clock_color_subtext
        text: Qt.formatDateTime(SessionContext.clock.date, "dddd")
    }

    StyledText {
        verticalAlignment: Text.AlignVCenter
        horizontalAlignment: Text.AlignHCenter
        color: Constants.clock_color_text
        text: Qt.formatDateTime(SessionContext.clock.date, "yyyy-MM-dd HH:mm")
    }
}
