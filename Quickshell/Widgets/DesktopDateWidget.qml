pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import Quickshell
import Quickshell.Wayland

import qs.Core.Configurations
import qs.Core.Components
import qs.Session.Services

// qmllint disable
PanelWindow {
// qmllint enable
    id: root

    anchors.top: true
    anchors.left: true

    implicitHeight: layout.height + (Constants.padding * 14)
    implicitWidth: layout.width + (Constants.padding * 16)

    // Place the window on the background layer (behind normal windows)
    WlrLayershell.layer: WlrLayer.Bottom

    // Ensure it doesn't reserve space or interfere with window managers
    exclusionMode: ExclusionMode.Ignore

    color: Constants.color_transparent

    ColumnLayout {
        id: layout
        spacing: 0
        anchors.verticalCenter: parent.verticalCenter
        anchors.horizontalCenter: parent.horizontalCenter

        StyledText {
            id: timeText
            text: Qt.formatDateTime(SessionContext.clock.date, "dddd, MMMM dd")
            font.pixelSize: 36
            color: Constants.color_light
        }
    }
}
