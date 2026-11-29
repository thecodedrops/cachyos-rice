pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import qs.Core.Configurations
import qs.Network.Services
import qs.Core.Components

ColumnLayout {
    id: root
    spacing: Constants.padding

    readonly property var networks: NetworkService.savedConnections
    readonly property int item_height: Constants.size * 1.5
    property int page_size: Math.min(5, root.networks.length)
    readonly property int capped_height: (item_height * page_size) + (Constants.spacing * Math.max(0, page_size - 1))

    Component.onCompleted: NetworkService.loadSavedConnections()

    StyledText {
        Layout.topMargin: (Constants.padding * 1.5)
        Layout.alignment: Qt.AlignVCenter
        text: "PREVIOUSLY SAVED NETWORKS"
        color: Constants.tab_color_ink_muted
        font.weight: 600
    }

    Loader {
        Layout.fillWidth: true
        sourceComponent: (root.networks.length > 0) ? _NetworksFoundComponent : _NoNetworkComponent
    }

    Component {
        id: _NetworksFoundComponent

        ListView {
            id: _ListViewNetworks
            Layout.fillWidth: true

            implicitHeight: root.capped_height
            Layout.preferredHeight: root.capped_height

            spacing: Constants.spacing
            clip: true

            model: root.networks.slice().sort((a, b) => {
                return a.name.localeCompare(b.name, undefined, { sensitivity: "accent", numeric: true });
            })

            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AlwaysOff }

            delegate: StyledBox {
                id: _NetworkItem
                width: _ListViewNetworks.width
                radius: Constants.radius

                required property var modelData

                readonly property string ssid: modelData.name || "Unknown Network"
                readonly property string uuid: modelData.uuid || ""
                readonly property string type: modelData.type || "unknown"

                implicitHeight: root.item_height

                color: Constants.network_color_background
                border.color: Constants.network_color_border
                border.width: 1

                RowLayout {
                    spacing: Constants.padding
                    anchors.fill: parent
                    anchors.leftMargin: Constants.padding * 1.25
                    anchors.rightMargin: Constants.padding * 1.25

                    StyledText {
                        text: (Constants.network_scramble_ssid) ? NetworkService.scramble(_NetworkItem.ssid) : _NetworkItem.ssid
                        color: Constants.network_color_ink_default
                        elide: Text.ElideRight
                    }

                    Item { Layout.fillWidth: true }

                    StyledText {
                        text: _NetworkItem.type.toUpperCase()
                        color: Constants.network_color_ink_muted
                        font.pixelSize: Constants.font_size_sm
                    }

                    ClickableWithFade {
                        implicitWidth: 76

                        topPadding: Constants.padding / 1.5
                        bottomPadding: Constants.padding / 1.5

                        ink_color_active: Constants.network_color_critical
                        ink_color_idle: Constants.network_color_ink_active
                        text: "Forget"

                        onClicked: NetworkService.forgetSavedConnection(_NetworkItem.uuid)
                    }
                }
            }
        }
    }

    Component {
        id: _NoNetworkComponent

        EmptyStateBanner {
            message: "No saved disconnected networks found"
            borderColor: Constants.network_color_inactive
            textColor: Constants.network_color_ink_muted
        }
    }
}
