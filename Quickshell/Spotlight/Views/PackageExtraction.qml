pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

import qs.Core.Configurations
import qs.Spotlight.Services
import qs.Notifications.Services
import qs.Core.Components
import qs.Core.Containers

ColumnLayout {
    id: root

    spacing: Constants.spacing

    signal completed

    readonly property int itemHeight: Constants.size
    readonly property int listViewHeight: 296

    component Context: QtObject {
        property string packagePath: ""
        property string packageDirectory: ""
        property string extractionDirectory: packageDirectory
    }

    property Context context: Context {}
    readonly property string extractionPath: `${Constants.package_extraction_target_directory}/${context.extractionDirectory}`

    property bool success: false

    ListModel { id: _TarballList }
    ListModel { id: _TarballDirectoryList }

    function refreshPackages() {
        PackageService.scanPackages(Constants.package_extraction_scan_directory, (items) => {
            _TarballList.clear();
            if (items.length > 0) _TarballList.append(items);
        });
    }

    function inspectSelectedTarball(path) {
        root.context.packagePath = path;
        PackageService.inspectTarball(path, (ok, folders) => {
            if (!ok) {
                root.context.packagePath = "";
                return;
            }
            _TarballDirectoryList.clear();
            if (folders.length > 0) _TarballDirectoryList.append(folders);
        });
    }

    function runExtraction() {
        PackageService.extractPackage({
            packagePath: root.context.packagePath,
            destinationPath: root.extractionPath,
            packageDirectory: root.context.packageDirectory
        }, (ok) => {
            if (!ok) return;
            root.success = true;
            _SuccessTimeout.start();
        });
    }

    StyledText {
        Layout.topMargin: Constants.padding
        Layout.alignment: Qt.AlignVCenter
        text: "PACKAGE INSTALLATION"
        color: Constants.spotlight_color_ink_muted
        font.weight: 600
    }

    ContentContainer {
        id: container
        Layout.fillWidth: true
        Layout.preferredHeight: container.implicitHeight

        content: (root.context.packagePath === "" || (PackageService.isTarball(root.context.packagePath) && PackageService.inspecting))
            ? _PackageSelectionComponent
            : _ExtractionComponent
    }

    Component {
        id: _PackageSelectionComponent

        ColumnLayout {
            spacing: Constants.spacing

            RowLayout {
                Layout.fillWidth: true

                StyledText {
                    color: Constants.spotlight_color_ink_active
                    font.pixelSize: Constants.font_size
                    text: "Select package"
                }

                Item { Layout.fillWidth: true }

                ClickableWithFade {
                    enabled: !PackageService.inspecting
                    padding: Constants.padding / 1.5
                    leftPadding: Constants.padding
                    rightPadding: Constants.padding
                    ink_color_idle: Constants.color_base
                    ink_color_active: Constants.color_sky
                    text: "Refresh"
                    onClicked: root.refreshPackages()
                }
            }

            ListView {
                id: _ListViewTarballs

                Layout.fillWidth: true
                Layout.preferredHeight: root.listViewHeight

                model: _TarballList
                clip: true
                spacing: 4

                delegate: Clickable {
                    id: _TarballItem

                    implicitWidth: _ListViewTarballs.width
                    implicitHeight: root.itemHeight
                    enabled: !PackageService.inspecting

                    required property string path
                    readonly property bool active: _TarballItem.containsMouse && enabled
                    readonly property bool inspecting: root.context.packagePath === path && PackageService.isTarball(path) && PackageService.inspecting

                    StyledBox {
                        anchors.fill: parent

                        radius: Constants.radius
                        colors.background: _TarballItem.active ? Constants.spotlight_color_background_active : Constants.spotlight_color_background_default
                        colors.border: Qt.alpha(Constants.spotlight_color_border, _TarballItem.active ? 0.5 : 0.25)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Constants.padding
                            anchors.rightMargin: Constants.padding
                            spacing: Constants.spacing

                            IconControl {
                                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                                size: 16
                                source: "Package.svg"
                                tint: _TarballItem.active ? Constants.spotlight_color_ink_active : Constants.spotlight_color_ink_muted
                            }

                            StyledText {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter

                                color: _TarballItem.enabled ? Constants.spotlight_color_ink_active : Constants.spotlight_color_ink_muted
                                text: PackageService.getPackageName(_TarballItem.path)
                            }

                            StyledText {
                                Layout.alignment: Qt.AlignVCenter
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter

                                visible: _TarballItem.inspecting
                                color: Constants.spotlight_color_ink_muted

                                text: "Inspecting..."
                            }
                        }
                    }

                    onClicked: {
                        if (PackageService.isAppImage(path)) {
                            root.context.packagePath = path;
                            root.context.packageDirectory = "";
                            root.context.extractionDirectory = PackageService.getDefaultFolderName(path);
                        } else {
                            root.inspectSelectedTarball(path);
                        }
                    }
                }

                StyledBox {
                    implicitWidth: _ListViewTarballs.width
                    implicitHeight: Constants.size + Constants.padding
                    visible: !PackageService.scanning && _TarballList.count === 0

                    radius: Constants.radius
                    colors.background: Constants.spotlight_color_background_default
                    colors.border: Qt.alpha(Constants.spotlight_color_border, 0.25)

                    StyledText {
                        anchors.centerIn: parent
                        color: Constants.spotlight_color_ink_muted
                        text: "No packages found in " + Constants.package_extraction_scan_directory
                    }
                }
            }

            Component.onCompleted: root.refreshPackages()
        }
    }

    Component {
        id: _ExtractionComponent

        ColumnLayout {
            id: _ExtractionComponentLayout

            readonly property bool selectedPackageIsAppImage: PackageService.isAppImage(root.context.packagePath)
            spacing: Constants.padding * 2

            RowLayout {
                Layout.fillWidth: true
                Layout.topMargin: Constants.padding
                spacing: Constants.spacing

                Column {
                    spacing: 1

                    StyledText {
                        color: Constants.spotlight_color_ink_active
                        font.pixelSize: Constants.font_size
                        text: _ExtractionComponentLayout.selectedPackageIsAppImage ? "Configure extraction folder" : "Select folder from tarball"
                    }

                    StyledText {
                        color: Constants.spotlight_color_ink_muted
                        font.pixelSize: Constants.font_size_sm
                        text: root.context.packagePath
                    }
                }

                Item { Layout.fillWidth: true }

                ClickableWithFade {
                    enabled: !PackageService.extracting && !root.success
                    padding: Constants.padding / 1.5
                    leftPadding: Constants.padding
                    rightPadding: Constants.padding
                    ink_color_active: Constants.color_red
                    ink_color_idle: Constants.color_base
                    muted_color: Constants.color_overlay
                    text: "Cancel"

                    onClicked: {
                        root.context.packagePath = "";
                        root.context.packageDirectory = "";
                        root.context.extractionDirectory = _ExtractionComponentLayout.selectedPackageIsAppImage ? "" : root.context.packageDirectory;
                    }
                }
            }

            ListView {
                id: _ListViewTarballDirectories

                Layout.fillWidth: true
                Layout.preferredHeight: root.listViewHeight
                visible: !_ExtractionComponentLayout.selectedPackageIsAppImage

                model: _TarballDirectoryList
                clip: true
                spacing: 4

                delegate: Clickable {
                    id: _TarballDirectoryItem

                    implicitWidth: _ListViewTarballDirectories.width
                    implicitHeight: root.itemHeight
                    enabled: !PackageService.extracting

                    required property string name
                    readonly property bool active: enabled && _TarballDirectoryItem.containsMouse
                    readonly property bool selected: root.context.packageDirectory === name

                    StyledBox {
                        anchors.fill: parent

                        radius: Constants.radius
                        colors.background: _TarballDirectoryItem.active ? Constants.spotlight_color_background_active : Constants.spotlight_color_background_default
                        colors.border: _TarballDirectoryItem.selected
                            ? Qt.alpha(Constants.color_green, 0.5)
                            : Qt.alpha(Constants.spotlight_color_border, _TarballDirectoryItem.active ? 0.5 : 0.25)

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: Constants.padding
                            anchors.rightMargin: Constants.padding
                            spacing: Constants.spacing

                            IconControl {
                                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                                size: 16
                                source: "Folder.svg"
                                tint: _TarballDirectoryItem.selected
                                    ? Constants.color_green
                                    : (_TarballDirectoryItem.active ? Constants.spotlight_color_ink_active : Constants.spotlight_color_ink_muted)
                            }

                            StyledText {
                                Layout.fillWidth: true
                                Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter

                                color: _TarballDirectoryItem.selected ? Constants.color_green : Constants.spotlight_color_ink_active
                                text: _TarballDirectoryItem.name
                            }
                        }
                    }

                    onClicked: root.context.packageDirectory = _TarballDirectoryItem.name
                }
            }

            ColumnLayout {
                spacing: 4

                StyledText {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                    Layout.leftMargin: 2
                    Layout.rightMargin: 2
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter

                    color: Constants.spotlight_color_ink_muted
                    text: _ExtractionComponentLayout.selectedPackageIsAppImage
                        ? `Destination: ${root.extractionPath}`
                        : `[Tarball]/${root.context.packageDirectory} → ${root.extractionPath}`
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.itemHeight

                    TextField {
                        id: _TextFieldDestinationFolder

                        enabled: !PackageService.extracting

                        Layout.fillWidth: true
                        Layout.fillHeight: true

                        leftPadding: Constants.padding
                        rightPadding: Constants.padding

                        verticalAlignment: TextInput.AlignVCenter

                        color: Constants.spotlight_color_ink_active
                        font.pixelSize: Constants.font_size
                        focus: true

                        placeholderTextColor: Qt.alpha(color, 0.5)
                        placeholderText: _ExtractionComponentLayout.selectedPackageIsAppImage ? "Enter destination folder name" : "Enter preferred directory for extraction"

                        text: _ExtractionComponentLayout.selectedPackageIsAppImage ? root.context.extractionDirectory : root.context.packageDirectory
                        onTextChanged: root.context.extractionDirectory = text

                        background: Rectangle {
                            color: _TextFieldDestinationFolder.activeFocus ? Constants.spotlight_color_background_active : Constants.spotlight_color_background_default
                            border.color: Qt.alpha(Constants.spotlight_color_border, _TextFieldDestinationFolder.activeFocus ? 0.50 : 0.15)
                            radius: Constants.radius
                        }

                        Keys.onReturnPressed: if (root.context.extractionDirectory.length > 0) root.runExtraction()
                    }

                    ClickableWithFade {
                        enabled: (_ExtractionComponentLayout.selectedPackageIsAppImage
                            ? root.context.extractionDirectory !== ""
                            : (root.context.packageDirectory !== "" && _TextFieldDestinationFolder.text !== ""))
                            && !PackageService.extracting && !root.success

                        padding: Constants.padding / 1.5
                        leftPadding: Constants.padding
                        rightPadding: Constants.padding

                        ink_color_active: Constants.color_green
                        ink_color_idle: Constants.color_base
                        muted_color: Constants.color_overlay

                        text: "Extract"
                        onClicked: root.runExtraction()
                    }
                }

                StyledText {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignVCenter | Qt.AlignLeft
                    Layout.leftMargin: 2
                    Layout.rightMargin: 2
                    visible: PackageService.extracting || root.success
                    horizontalAlignment: Text.AlignLeft
                    verticalAlignment: Text.AlignVCenter

                    color: root.success ? Constants.color_green : Constants.color_yellow
                    text: root.success ? "Extraction completed!" : "Extraction in progress..."
                }
            }
        }
    }

    Timer {
        id: _SuccessTimeout
        interval: 1000
        repeat: false

        readonly property string packageName: PackageService.getPackageName(root.context.packagePath)

        onTriggered: {
            NotificationService.push(
                "Extraction Completed",
                `Package: ${packageName}\nExtracted to ${root.extractionPath}`
            );
            root.completed();
        }
    }
}
