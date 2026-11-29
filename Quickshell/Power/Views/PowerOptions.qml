pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import qs.Core.Configurations
import qs.Session.Services
import qs.Power.Services
import qs.Core.Components

RowLayout {
    id: root
    spacing: Constants.spacing

    property int max_height: 0

    Repeater {
        model: [
            {
                title: "Shutdown",
                desc: "Turn computer off",
                vector: "Power.svg",
                accent: Constants.power_color_shutdown,
                action: () => PowerService.shutdown()
            },
            {
                title: "Reboot",
                desc: "Restart the machine",
                vector: "Reboot.svg",
                accent: Constants.power_color_reboot,
                action: () => PowerService.reboot()
            },
            {
                title: "Suspend",
                desc: "Low power state",
                vector: "Suspend.svg",
                accent: Constants.power_color_suspend,
                action: () => PowerService.suspend()
            },
            {
                title: "Log Out",
                desc: "End session",
                vector: "Logout.svg",
                accent: Constants.power_color_logout,
                action: () => PowerService.logout()
            },
            {
                title: "Lock",
                desc: "Lock session",
                vector: "Lock.svg",
                accent: Constants.power_color_lock,
                action: () => SessionContext.lock() 
            }
        ]

        delegate: ClickableWithSweep {
            Layout.fillWidth: modelData.title
            Layout.preferredWidth: modelData.title ? 0 : Constants.size * 1.5
            Layout.preferredHeight: Constants.size * 1.5

            padding: Constants.padding

            required property var modelData

            vector: modelData.vector

            background_color: Constants.power_color_background
            border_color: Constants.power_color_border
            ink_color_active: modelData.accent
            ink_color_idle: Constants.power_color_ink_active

            text: modelData.title

            onClicked: modelData.action()
        }
    }
}
