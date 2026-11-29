pragma ComponentBehavior: Bound

import QtQuick

import qs.Core.Configurations

Rectangle {
    component ColorStyles: QtObject {
        property color background: Constants.color_surface
        property color border: Constants.color_subtext
    }

    property ColorStyles colors: ColorStyles {}

    color: colors.background
    border.color: colors.border
    border.width: 1
    radius: 0
    antialiasing: true
    clip: true

    Behavior on color { ColorAnimation { duration: Constants.animation_duration } }
    Behavior on border.color { ColorAnimation { duration: Constants.animation_duration } }
    Behavior on radius { NumberAnimation { duration: Constants.animation_duration } }
}
