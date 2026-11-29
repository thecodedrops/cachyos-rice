pragma ComponentBehavior: Bound

import QtQuick

import qs.Core.Configurations

ClickableBase {
    id: root
    property int radius: (active) ? Constants.radius * 1.75 : Constants.radius

    property int border_width: 1

    property color border_color: Qt.alpha(ink_color_active, 0.5)
    property color background_color: Qt.alpha(ink_color_active, 0.05)

    Behavior on radius {
        SpringAnimation {
            spring: 4.0
            damping: 0.35
            mass: 1.0
        }
    }
}
