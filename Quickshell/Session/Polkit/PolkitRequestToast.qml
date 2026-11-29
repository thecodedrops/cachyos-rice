pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Quickshell.Services.Polkit

import qs.Core.Configurations
import qs.Core.Components

StyledBox {
    id: control
    signal dismiss

    required property PolkitAgent agent

    // qmllint disable
    readonly property AuthFlow flow: agent?.flow ?? null
    // qmllint enable

    visible: agent && agent.isActive
    enabled: agent && agent.isActive

    implicitHeight: content.implicitHeight + Constants.padding * 2
    implicitWidth: Math.max(content.implicitWidth + Constants.padding * 2, 350)

    ColumnLayout {
        id: content
        anchors.fill: parent
        anchors.margins: Constants.padding
        spacing: Constants.padding

        RowLayout {
            Layout.fillWidth: true
            spacing: Constants.padding

            IconControl {
                source: "Key.svg"
                size: Constants.icon_size
                tint: Constants.default_color_accent
            }

            StyledText {
                Layout.fillWidth: true
                horizontalAlignment: Qt.AlignLeft
                text: (control.flow?.failed) ? "Authentication Failed" : "Authentication Required"
                color: (control.flow?.failed) ? Constants.color_red : Constants.color_text
                wrapMode: Text.WordWrap
                font.pixelSize: Constants.font_size ?? 14
            }
        }

        StyledText {
            Layout.fillWidth: true
            horizontalAlignment: Qt.AlignLeft
            text: control.flow?.message ?? ""
            color: Constants.color_text
            wrapMode: Text.WordWrap
            font.pixelSize: Constants.font_size ?? 14
        }

        TextField {
            id: _PolkitTextField

            Layout.fillWidth: true
            implicitHeight: Constants.size - (Constants.padding)
            padding: Constants.padding / 2
            echoMode: TextInput.Password
            placeholderText: "Enter password..."
            placeholderTextColor: Constants.polkit_color_ink_muted
            font.family: Constants.font_family
            color: Constants.polkit_color_ink_default

            background: Rectangle {
                color: Constants.polkit_color_background
                radius: Constants.radius / 2
                border.color: (control.flow?.failed) ? Constants.color_red : _PolkitTextField.activeFocus ? Constants.polkit_color_ink_muted : Constants.polkit_color_border
                border.width: 1
            }

            onAccepted: if (control.flow) {
                control.flow.submit(_PolkitTextField.text);
                _PolkitTextField.text = "";
            }

            Keys.onEscapePressed: {
                _PolkitTextField.text = "";
                control.dismiss();
            }
        }
    }

    Component.onCompleted: {
        _PolkitTextField.forceActiveFocus();
    }
}
