pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import Quickshell

import qs.Core.Configurations
import qs.Core.Services
import qs.Spotlight.Services
import qs.Core.Components
import qs.Notifications.Services

ColumnLayout {
    id: root

    required property int page_size
    readonly property string default_app_icon: "application-x-executable"

    property bool showHiddenApps: false

    readonly property bool _CalculatorModeActive: _SearchTextField.text.startsWith("=")
    readonly property string calcResult: _CalculatorModeActive
        ? CalculatorService.evaluate(_SearchTextField.text.slice(1))
        : ""

    spacing: Constants.spacing

    TextInput {
        id: _ClipboardHelper
        visible: false
    }

    function copyToClipboard(equation, result) {
        _ClipboardHelper.text = result;
        _ClipboardHelper.selectAll();
        _ClipboardHelper.copy();
        NotificationService.push("Copied: Calculation Result", `${equation.replace(/^=+/, "")} = ${result}`);
    }

    ListModel {
        id: _SearchResults
        function update() {
            if (root._CalculatorModeActive) {
                _SearchResults.clear();
                _ApplicationsView.currentIndex = -1;
                return;
            }

            const matches = LauncherService.filterApplications(_SearchTextField.text, root.showHiddenApps);

            const desiredMap = new Map();
            for (let i = 0; i < matches.length; i++) {
                const app = matches[i];
                desiredMap.set(app.id, {
                    id: app.id,
                    name: app.name,
                    icon: app.icon ? app.icon : root.default_app_icon,
                    app: app
                });
            }

            for (let i = _SearchResults.count - 1; i >= 0; i--) {
                const item = _SearchResults.get(i);
                if (!desiredMap.has(item.id)) {
                    _SearchResults.remove(i);
                }
            }

            for (let i = 0; i < matches.length; i++) {
                const app = matches[i];
                const desiredData = desiredMap.get(app.id);

                if (i >= _SearchResults.count) {
                    _SearchResults.append(desiredData);
                } else {
                    const currentItem = _SearchResults.get(i);
                    if (currentItem.id !== app.id) {
                        let existingIndex = -1;
                        for (let j = i + 1; j < _SearchResults.count; j++) {
                            if (_SearchResults.get(j).id === app.id) {
                                existingIndex = j;
                                break;
                            }
                        }

                        if (existingIndex !== -1) {
                            _SearchResults.move(existingIndex, i, 1);
                        } else {
                            _SearchResults.insert(i, desiredData);
                        }
                    } else {
                        _SearchResults.set(i, desiredData);
                    }
                }
            }

            _ApplicationsView.currentIndex = matches.length > 0 ? 0 : -1;
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: Constants.spacing

        TextField {
            id: _SearchTextField

            Layout.fillWidth: true
            Layout.preferredHeight: Constants.spotlight_item_height

            readonly property int _padding: (_SearchTextField.implicitHeight - font.pixelSize) / 1.5

            leftPadding: Constants.spotlight_icon_size + _padding + Constants.padding
            rightPadding: Constants.spotlight_icon_size
                + _padding
                + (root.calcResult.length > 0 ? _CalculatorPreviewLabel.implicitWidth + Constants.padding : 0)

            verticalAlignment: TextInput.AlignVCenter

            color: Constants.spotlight_color_ink_active
            font.pixelSize: Constants.font_size
            focus: true

            placeholderText: Constants.spotlight_search_placeholder
            placeholderTextColor: Qt.alpha(color, 0.5)

            IconControl {
                leftPadding: _SearchTextField._padding
                rightPadding: _SearchTextField._padding
                anchors.verticalCenter: parent.verticalCenter
                size: Constants.spotlight_icon_size
                source: "Search.svg"
                tint: Qt.alpha(Constants.spotlight_color_ink_muted, (_SearchTextField.activeFocus) ? 0.60 : 0.20)
            }

            ClickableBase {
                id: _CalculatorPreviewLabel
                anchors.right: _VisibilityToggle.left
                anchors.rightMargin: Constants.padding
                anchors.verticalCenter: parent.verticalCenter

                visible: root.calcResult.length > 0
                text: root.calcResult

                ink_color_idle: Qt.alpha(Constants.spotlight_color_ink_muted, 0.70)
                ink_color_active: Qt.alpha(Constants.spotlight_color_ink_muted, 1)

                font.pixelSize: _SearchTextField.font.pixelSize

                onClicked: root.copyToClipboard(_SearchTextField.text, text)
            }

            ClickableBase {
                id: _VisibilityToggle
                size: Constants.spotlight_icon_size
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.rightMargin: _SearchTextField._padding
                vector: root.showHiddenApps ? "Eye.svg" : "Eye-Off.svg"
                ink_color_idle: Constants.spotlight_color_ink_muted
                ink_color_active: Constants.spotlight_color_ink_active
                active: root.showHiddenApps
                onClicked: {
                    root.showHiddenApps = !root.showHiddenApps;
                    _SearchTextField.forceActiveFocus();
                    _SearchResults.update();
                }
            }

            background: Rectangle {
                color: (_SearchTextField.activeFocus) ? Constants.spotlight_color_background_active : Constants.spotlight_color_background_default
                border.color: Qt.alpha(Constants.spotlight_color_border, (_SearchTextField.activeFocus) ? 0.50 : 0.15)
                radius: Constants.radius
            }

            Keys.onEscapePressed: EventOrchestrator.consoleDismissContentEvent()

            Keys.onReturnPressed: {
                if (!root._CalculatorModeActive && _SearchResults.count > 0 && _ApplicationsView.currentIndex >= 0) {
                    _SearchResults.get(_ApplicationsView.currentIndex).app.execute();
                    EventOrchestrator.consoleDismissContentEvent();
                }
            }

            Keys.onUpPressed: {
                if (_ApplicationsView.currentIndex > 0) {
                    _ApplicationsView.currentIndex -= 1;
                }
            }

            Keys.onDownPressed: {
                if (_ApplicationsView.currentIndex < _SearchResults.count - 1) {
                    _ApplicationsView.currentIndex += 1;
                } else if (_SearchResults.count > 0) {
                    _ApplicationsView.currentIndex = 0;
                }
            }

            Component.onCompleted: _SearchTextField.forceActiveFocus()

            HoverHandler { cursorShape: Qt.IBeamCursor }
        }
    }

    Applications {
        id: _ApplicationsView
        model: _SearchResults
        spacing: root.spacing
        Layout.fillWidth: true

        visible: !root._CalculatorModeActive

        item_height: Constants.spotlight_item_height
        page_size: root.page_size

        Component.onCompleted: _SearchResults.update()
    }

    Connections {
        target: _SearchTextField
        function onTextChanged() { _SearchResults.update(); }
    }

    Connections {
        target: DesktopEntries
        function onApplicationsChanged() { _SearchResults.update(); }
    }
}