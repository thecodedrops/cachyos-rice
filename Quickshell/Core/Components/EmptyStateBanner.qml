pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs.Core.Configurations

Rectangle {
    id: root

    required property string message
    property color borderColor: Constants.color_surface
    property color backgroundColor: Qt.alpha(borderColor, 0.15)
    property color textColor: Constants.color_subtext

    Layout.fillWidth: true
    implicitHeight: label.implicitHeight + Constants.padding * 3
    radius: Constants.radius
    color: root.backgroundColor
    border.width: 1
    border.color: root.borderColor

    StyledText {
        id: label
        leftPadding: Constants.padding * 1.5
        rightPadding: Constants.padding * 1.5
        anchors.verticalCenter: parent.verticalCenter
        text: root.message
        color: root.textColor
    }

    Behavior on opacity {
        NumberAnimation { duration: Constants.animation_duration }
    }
}
