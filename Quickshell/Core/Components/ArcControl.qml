pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Shapes

import qs.Core.Configurations

Item {
    id: control

    property real ratio: 1.0

    property real animatedRatio: 0.0
    property real stroke: 2

    component ColorStyles: QtObject {
        property color arc: Constants.color_subtext
        property color track: Constants.color_surface
    }

    property ColorStyles colors: ColorStyles {}

    implicitWidth: 16
    implicitHeight: 16

    readonly property real center: width / 2

    NumberAnimation {
        id: _EntryAnim
        target: control
        property: "animatedRatio"
        from: 0.0
        to: control.ratio
        duration: 300
        easing.type: Easing.OutCubic
        onFinished: control.animatedRatio = Qt.binding(() => control.ratio)
    }

    Component.onCompleted: _EntryAnim.start()

    Shape {
        anchors.fill: parent
        layer.enabled: true
        layer.samples: 20

        ShapePath {
            fillColor: Constants.color_transparent
            strokeColor: control.colors.track
            strokeWidth: control.stroke

            PathAngleArc {
                centerX: control.center
                centerY: control.center
                radiusX: control.center - control.stroke
                radiusY: control.center - control.stroke
                startAngle: 0
                sweepAngle: 360
            }
        }

        ShapePath {
            fillColor: Constants.color_transparent
            strokeColor: control.colors.arc
            strokeWidth: control.stroke
            capStyle: ShapePath.RoundCap

            PathAngleArc {
                centerX: control.center
                centerY: control.center
                radiusX: control.center - control.stroke
                radiusY: control.center - control.stroke
                startAngle: -90
                sweepAngle: 360 * Math.max(0, Math.min(1, control.animatedRatio))
            }
        }
    }
}
