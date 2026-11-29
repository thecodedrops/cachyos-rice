pragma ComponentBehavior: Bound

import QtQuick

import Quickshell
import Quickshell.Wayland

import qs.Core.Configurations
import qs.Notifications.Services

// qmllint disable
PanelWindow {
// qmllint enable
    id: container

    anchors.bottom: true
    anchors.top: true
    anchors.right: true

    focusable: false
    color: Constants.color_transparent

    // qmllint disable
    visible: NotificationService.notifications.values.length > 0
    // qmllint enable

    mask: Region { item: _NotificationList }

    readonly property int _padding: Constants.notification_offset
    readonly property int _animationDuration: Constants.animation_duration

    implicitWidth: Constants.notification_width + (_padding * 2)

    exclusionMode: ExclusionMode.Ignore

    WlrLayershell.namespace: Constants.namespace
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    ListView {
        id: _NotificationList
        model: NotificationService.notifications

        anchors.bottom: parent.bottom
        anchors.right: parent.right
        anchors.margins: container._padding

        width: Constants.notification_width
        implicitWidth: Constants.notification_width
        implicitHeight: contentHeight

        spacing: Constants.padding
        interactive: false
        verticalLayoutDirection: ListView.BottomToTop

        HoverHandler { id: _ListViewHoverHandler }
        property alias hovered: _ListViewHoverHandler.hovered

        displaced: Transition {
            NumberAnimation {
                properties: "y"
                duration: container._animationDuration
                easing.type: Easing.OutCubic
            }
        }

        delegate: NotificationCard {
            listHovered: _NotificationList.hovered
            screenName: container.screen.name
        }
    }
}
