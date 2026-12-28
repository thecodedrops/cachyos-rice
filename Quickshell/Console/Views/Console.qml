pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts

import Quickshell

import qs.Core.Configurations
import qs.Core.Services
import qs.Core.Components
import qs.Core.Containers
import qs.Power.Views
import qs.Audio.Views
import qs.Session.Services
import qs.Display.Views
import qs.Network.Views
import qs.Battery.Views
import qs.Bluetooth.Views
import qs.Spotlight.Views

StyledBox {
    id: root
    required property ShellScreen screen

    property bool _ready: false

    readonly property int _gap: Constants.spacing / 1.5
    readonly property int _padding: Constants.padding * 3
    readonly property Component default_content: Launchpad { page_size: 8 }

    property Component content: root.navigation_stack.length > 0 ? root.navigation_stack[root.navigation_stack.length - 1] : root.default_content
    property list<Component> navigation_stack: [default_content]

    colors.background: Constants.console_color_background
    colors.border: Constants.console_color_border

    radius: Constants.radius * 2

    implicitWidth: content_layout.implicitWidth
    implicitHeight: content_layout.implicitHeight + (root._padding * 2)

    function back() {
        if (root.navigation_stack.length > 1) {
            const updated_stack = root.navigation_stack.slice(0, -1);
            root.navigation_stack = updated_stack;
        }
    }

    function navigate(_content) {
        // Toggling back to default if re-selecting current content
        if (_content === root.content) {
            root.navigation_stack = [root.default_content];
            return;
        }

        if (Constants.console_disable_navigation) {
            root.navigation_stack = [_content];
            return;
        }

        const filteredStack = root.navigation_stack.filter(item => item !== _content);
        filteredStack.push(_content);

        root.navigation_stack = filteredStack;
    }

    ColumnLayout {
        id: content_layout

        anchors.left: parent.left
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter

        spacing: root._gap * 2
        visible: root.opacity > 0.1

        // --- Header Row ---
        RowLayout {
            Layout.fillWidth: true

            Layout.leftMargin: root._padding
            Layout.rightMargin: root._padding
            spacing: root._gap

            ClockControl { Layout.alignment: Qt.AlignTop }

            Item { Layout.fillWidth: true }

            BluetoothControl {
                Layout.maximumWidth: Constants.bluetooth_control_max_width
                active: root.content === bluetooth_devices
                onClicked: root.navigate(bluetooth_devices)
                Component { id: bluetooth_devices; BluetoothDevices {} }
            }

            NetworkControl {
                Layout.maximumWidth: Constants.network_control_max_width
                active: root.content === network_devices
                onClicked: root.navigate(network_devices)

                Component {
                    id: network_devices
                    NetworkDevices { onOptionsViewClicked: root.navigate(network_options) }
                }

                Component {
                    id: network_options
                    NetworkDeviceSaved { Layout.fillWidth: true }
                }
            }

            BatteryControl {
                active: root.content === battery_profiles
                onClicked: root.navigate(battery_profiles)
                Component { id: battery_profiles; BatteryProfiles { max_height: 160 } }
            }

            PowerControl {
                active: root.content === power_options
                onClicked: root.navigate(power_options)
                Component { id: power_options; PowerOptions { max_height: 160 } }
            }
        }

        // --- Widgets Row ---
        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: root._padding
            Layout.rightMargin: root._padding
            spacing: root._gap

            MuteControl {
                radius: (muted) ? Constants.icon_size : Constants.radius
            }

            Clickable {
                id: volume_wrapper
                Layout.fillWidth: true
                implicitHeight: volume_control.implicitHeight

                readonly property bool active: root.content === audio_devices

                VolumeControl {
                    id: volume_control
                    radius: Constants.radius

                    readonly property bool hovered: volume_wrapper.containsMouse

                    styles.background_color: Constants.control_color_background_default
                    styles.border_color: (hovered || volume_wrapper.active)
                        ? Qt.alpha(Constants.volume_control_color_ink_default, 0.20)
                        : Constants.control_color_border_default

                    styles.track_color: Constants.volume_control_color_track
                    styles.accent_color: Constants.volume_control_color_ink_active

                    styles.animate_on_start: true

                    border.width: 1

                    Behavior on styles.border_color { ColorAnimation { duration: Constants.animation_duration } }
                }

                onClicked: root.navigate(audio_devices)
                Component { id: audio_devices; AudioDevices {} }
            }

            BrightnessControl {
                Layout.fillWidth: true
                radius: Constants.radius

                styles.background_color: Constants.control_color_background_default
                styles.border_color: Constants.control_color_border_default

                styles.track_color: Constants.display_control_color_track
                styles.accent_color: Constants.display_control_color_active

                styles.animate_on_start: true

                border.width: 1
            }

            KeepAwakeControl {
                inhibitor: SessionContext.idle_inhibitor
                persist_border_color: false
                radius: (active) ? Constants.icon_size : Constants.radius
            }
        }

        // --- Main Container ---
        ContentContainer {
            id: main_container
            Layout.fillWidth: true
            Layout.preferredHeight: main_container.implicitHeight
            Layout.leftMargin: root._padding
            Layout.rightMargin: root._padding

            content: (!root._ready) ? null : root.content

            onDismissed: EventOrchestrator.consoleCloseEvent()

            Connections {
                target: EventOrchestrator
                function onConsoleDismissContentEvent() {
                    main_container.dismiss();
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: root._padding
            Layout.rightMargin: root._padding
            Layout.topMargin: root._padding / 2

            spacing: root._gap

            ClickableWithAccent {
                visible: (opacity) > 0
                opacity: (root.navigation_stack.length > 1) ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 200 } }

                size: Constants.icon_size
                padding: Constants.padding
                radius: Constants.icon_size

                vector: "Arrow-Left.svg"

                background_color: Constants.control_color_background_default
                border_color: Constants.control_color_border_default

                ink_color_idle: Constants.control_color_ink_default
                ink_color_active: Constants.control_color_ink_active

                onClicked: root.back()
            }

            Item { Layout.fillWidth: true }

            DisplayControl {
                active: root.content === display_management
                onClicked: root.navigate(display_management)
                Component {
                    id: display_management
                    DisplayManagement {
                        implicitHeight: 400
                        screen: root.screen
                    }
                }
            }

            ClickableWithAccent {
                size: Constants.icon_size
                padding: Constants.padding
                radius: Constants.icon_size

                vector: "Folder.svg"

                background_color: Constants.control_color_background_default
                border_color: Constants.control_color_border_default

                ink_color_idle: Constants.control_color_ink_default
                ink_color_active: Constants.control_color_ink_active

                active: root.content === notes_utility
                onClicked: root.navigate(notes_utility)

                Component {
                    id: notes_utility
                    NotesUtility { }
                }
            }

            ClickableWithAccent {
                size: Constants.icon_size
                padding: Constants.padding
                radius: Constants.icon_size

                vector: "Applications.svg"

                background_color: Constants.control_color_background_default
                border_color: Constants.control_color_border_default

                ink_color_idle: Constants.control_color_ink_default
                ink_color_active: Constants.control_color_ink_active

                active: root.content === app_installer
                onClicked: root.navigate(app_installer)

                Component {
                    id: app_installer
                    PackageExtraction { onCompleted: root.back() }
                }
            }
        }
    }

    Component.onCompleted: _ready = true
}
