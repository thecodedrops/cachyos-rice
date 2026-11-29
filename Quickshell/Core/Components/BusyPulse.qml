pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs.Core.Configurations

Item {
    id: root

    property color pulseColor: Constants.color_yellow
    property int dotSize: 10
    property int horizontalPadding: Constants.padding

    implicitWidth: 96
    Layout.fillHeight: true

    Rectangle {
        id: ball
        anchors.verticalCenter: parent.verticalCenter

        implicitHeight: root.dotSize
        implicitWidth: implicitHeight

        color: root.pulseColor
        radius: implicitHeight

        readonly property real minX: root.horizontalPadding
        readonly property real maxX: root.width - ball.width - root.horizontalPadding

        SequentialAnimation on x {
            loops: Animation.Infinite
            running: true

            NumberAnimation {
                from: ball.minX
                to: ball.maxX
                duration: Constants.animation_duration * 2
                easing.type: Easing.InOutQuad
            }

            NumberAnimation {
                from: ball.maxX
                to: ball.minX
                duration: Constants.animation_duration * 2
                easing.type: Easing.InOutQuad
            }
        }
    }
}
