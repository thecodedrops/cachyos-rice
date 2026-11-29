pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Quickshell.Bluetooth

import qs.Core.Configurations
import qs.Bluetooth.Services
import qs.Core.Components

ColumnLayout {
    id: root

    // qmllint disable
    readonly property BluetoothAdapter adapter: BluetoothService.adapter
    property int page_size: Math.min(5, BluetoothService.deviceCount)
    // qmllint enable

    readonly property int item_height: Constants.size * 1.5
    readonly property int capped_height: (item_height * page_size) + (Constants.spacing * Math.max(0, page_size - 1))

    RowLayout {
        Layout.topMargin: Constants.padding
        Layout.fillWidth: true

        spacing: Constants.spacing

        // Discovery Timer Progress Indicator
        BarControl {
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.maximumHeight: Constants.size
            Layout.topMargin: 4
            Layout.bottomMargin: 4

            value: BluetoothService.discoveryProgress
            blink: false
            length: 25
            radius: Constants.radius / 2
            spacing: Constants.spacing / 2

            styles.color_idle: Qt.alpha(Constants.bluetooth_color_inactive, 0.5)
            styles.color_active: Constants.bluetooth_color_busy
        }

        ClickableWithFade {
            implicitWidth: 108
            implicitHeight: Constants.size - (Constants.padding / 2)

            enabled: BluetoothService.enabled
            ink_color_active: BluetoothService.discovering ? Constants.bluetooth_color_critical : Constants.bluetooth_color_active
            ink_color_idle: Constants.bluetooth_color_ink_active

            muted_color: Constants.bluetooth_color_inactive
            text: BluetoothService.discovering ? "Stop Scan" : "Scan Devices"
            onClicked: BluetoothService.toggleDiscovery()
        }

        // Power Toggle Button
        ClickableWithFade {
            implicitHeight: Constants.size - (Constants.padding / 2)
            implicitWidth: Constants.size - (Constants.padding / 2)
            padding: Constants.padding

            active: BluetoothService.enabled

            ink_color_idle: Constants.bluetooth_color_ink_active
            ink_color_active: Constants.bluetooth_color_active
            border_color: Constants.bluetooth_color_active

            vector: "Power.svg"

            onClicked: BluetoothService.togglePower()

            Behavior on radius { NumberAnimation { duration: 100; easing.type: Easing.OutCubic } }
        }
    }

    Component {
        id: _DevicesFoundComponent
        ListView {
            id: _DevicesListView
            Layout.fillWidth: true

            implicitHeight: root.capped_height
            Layout.preferredHeight: root.capped_height

            spacing: Constants.spacing
            clip: true

            // qmllint disable
            model: root.adapter?.devices?.values ?? []
            // qmllint enable

            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOff }

            delegate: StyledBox {
                id: _DeviceItem
                width: _DevicesListView.width
                radius: Constants.radius

                readonly property int _padding: Constants.padding * 1.25

                implicitHeight: root.item_height

                required property BluetoothDevice modelData

                readonly property string icon: modelData?.icon ?? ""
                readonly property bool connected: modelData?.connected ?? false
                readonly property bool pairing: modelData?.pairing ?? false
                readonly property bool paired: modelData?.paired ?? false
                readonly property string address: modelData?.address ?? ""
                readonly property string device_name: modelData?.name || modelData?.address || "Unknown Device"

                // qmllint disable
                readonly property bool state_changing: (modelData?.state === BluetoothDeviceState.Connecting || modelData?.state === BluetoothDeviceState.Disconnecting)
                readonly property string connection_state: {
                    if (!modelData) return "";
                    switch (modelData.state) {
                        case BluetoothDeviceState.Connected: return "Connected";
                        case BluetoothDeviceState.Connecting: return "Connecting...";
                        case BluetoothDeviceState.Disconnecting: return "Disconnecting...";
                        default: return modelData.paired ? "Paired" : "Available";
                    }
                }
                // qmllint enable

                readonly property color accent: Constants.bluetooth_color_active

                color: Constants.bluetooth_color_background
                border.color: (modelData.blocked)
                    ? Qt.alpha(Constants.bluetooth_color_critical, 0.5)
                    : (connected ? Qt.alpha(accent, 0.5) : Constants.bluetooth_color_border)
                border.width: 1

                Behavior on border.color { ColorAnimation { duration: Constants.animation_duration } }

                RowLayout {
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: _DeviceItem._padding
                    anchors.rightMargin: _DeviceItem._padding

                    spacing: Constants.spacing

                    Column {
                        spacing: 1
                        Layout.fillWidth: true
                        Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                        StyledText {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                            text: _DeviceItem.device_name
                            color: _DeviceItem.connected ? _DeviceItem.accent : Constants.bluetooth_color_ink_default
                            elide: Text.ElideRight
                        }

                        StyledText {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter
                            text: _DeviceItem.connection_state + (_DeviceItem.modelData.batteryAvailable ? ` | Battery: ${(_DeviceItem.modelData.battery * 100).toFixed(0)}%` : "")
                            color: Constants.bluetooth_color_ink_muted
                            font.pixelSize: Constants.font_size - 1
                            visible: _DeviceItem.connection_state !== ""
                        }
                    }

                    Row {
                        id: _DeviceItemStatus
                        spacing: Constants.spacing

                        readonly property color muted: Qt.alpha(Constants.bluetooth_color_ink_muted, 0.5)

                        ClickableBase {
                            Layout.fillHeight: true
                            implicitWidth: implicitHeight

                            active: _DeviceItem.modelData.blocked

                            ink_color_active: Constants.bluetooth_color_critical
                            ink_color_idle: _DeviceItemStatus.muted
                            vector: "Block.svg"

                            onClicked: _DeviceItem.modelData.blocked = !_DeviceItem.modelData.blocked
                        }

                        ClickableBase {
                            Layout.fillHeight: true
                            implicitWidth: implicitHeight

                            active: _DeviceItem.modelData.wakeAllowed

                            ink_color_active: Constants.bluetooth_color_busy
                            ink_color_idle: _DeviceItemStatus.muted
                            vector: "Bolt.svg"

                            onClicked: _DeviceItem.modelData.wakeAllowed = !_DeviceItem.modelData.wakeAllowed
                        }

                        ClickableBase {
                            Layout.fillHeight: true
                            implicitWidth: implicitHeight

                            active: _DeviceItem.modelData.trusted

                            ink_color_active: Constants.bluetooth_color_secure
                            ink_color_idle: _DeviceItemStatus.muted
                            vector: "Shield.svg"

                            onClicked: _DeviceItem.modelData.trusted = !_DeviceItem.modelData.trusted
                        }

                        ClickableBase {
                            Layout.fillHeight: true
                            implicitWidth: implicitHeight

                            active: _DeviceItem.modelData.bonded

                            ink_color_active: Constants.bluetooth_color_saved
                            ink_color_idle: _DeviceItemStatus.muted
                            vector: (active) ? "Tag-Filled.svg" : "Tag-Outline.svg"
                        }
                    }

                    Row {
                        spacing: Constants.spacing
                        Layout.fillHeight: true
                        Layout.topMargin: _DeviceItem._padding * 2
                        Layout.bottomMargin: _DeviceItem._padding * 2

                        Loader {
                            Layout.preferredWidth: implicitWidth
                            Layout.fillHeight: true
                            Layout.alignment: Qt.AlignVCenter

                            sourceComponent: (_DeviceItem.state_changing) ? _BusyActionComponent : _ConnectActionComponent

                            Component {
                                id: _ConnectActionComponent

                                ClickableWithFade {
                                    implicitWidth: 84

                                    topPadding: Constants.padding / 1.5
                                    bottomPadding: Constants.padding / 1.5

                                    ink_color_active: (_DeviceItem.connected) ? Constants.bluetooth_color_critical : Constants.bluetooth_color_active
                                    ink_color_idle: Constants.bluetooth_color_ink_active
                                    text: (_DeviceItem.connected) ? "Disconnect" : (_DeviceItem.paired ? "Connect" : "Pair")

                                    onClicked: BluetoothService.handlePrimaryAction(_DeviceItem.modelData)
                                }
                            }

                            Component {
                                id: _BusyActionComponent

                                BusyPulse {
                                    pulseColor: Constants.bluetooth_color_busy
                                }
                            }
                        }

                        ClickableWithFade {
                            Layout.fillHeight: true
                            implicitWidth: implicitHeight
                            padding: Constants.padding / 1.5

                            enabled: _DeviceItem.paired

                            readonly property color accent: (!_DeviceItem.paired)
                                ? Constants.bluetooth_color_inactive
                                : Constants.bluetooth_color_critical

                            ink_color_active: accent
                            border_color: Qt.alpha(accent, 0.5)
                            ink_color_idle: Constants.bluetooth_color_ink_active

                            vector: "Dismiss.svg"
                            radius: Constants.radius

                            onClicked: BluetoothService.forget(_DeviceItem.modelData)
                        }
                    }
                }
            }
        }
    }

    Component {
        id: _NoDeviceFoundComponent

        EmptyStateBanner {
            message: "No Bluetooth devices found"
            borderColor: Constants.bluetooth_color_inactive
            textColor: Constants.bluetooth_color_ink_muted
        }
    }

    Loader {
        Layout.fillWidth: true
        sourceComponent: (!BluetoothService.enabled) ? _OfflineComponent :
            (root.page_size > 0) ? _DevicesFoundComponent : _NoDeviceFoundComponent
    }

    Component {
        id: _OfflineComponent

        EmptyStateBanner {
            message: "Bluetooth adapter is turned off"
            borderColor: Qt.alpha(Constants.bluetooth_color_inactive, 0.5)
            backgroundColor: Qt.alpha(Constants.bluetooth_color_inactive, 0.15)
            textColor: Constants.bluetooth_color_ink_muted
        }
    }
}
