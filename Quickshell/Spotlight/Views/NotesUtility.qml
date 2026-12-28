pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell.Io

import qs.Core.Configurations
import qs.Core.Services
import qs.Notifications.Services
import qs.Core.Components
import qs.Core.Containers
import qs.Core.Utilities

ColumnLayout {
    id: root

    spacing: Constants.spacing

    readonly property int itemHeight: Constants.size
    readonly property int listViewHeight: 296

	FileView {
	    id: _NotesFile
	    path: Debug.uri(Constants.notes_storage_file_path)
	    
		onLoaded: {
			let content = text();
            if (content && content.trim() !== "") {
                let parsedNotes = JSON.parse(content);
                NotesService.notes.clear();
                for (let i = 0; i < parsedNotes.length; i++) {
                    NotesService.notes.append(parsedNotes[i]);
                }
            }
		}
	}

    function persistNotes() {
        try {
            let notesArray = [];
            for (let i = 0; i < NotesService.notes.count; i++) {
                let item = NotesService.notes.get(i);
                notesArray.push({
                    "noteText": item.noteText,
                    "timestamp": item.timestamp
                });
            }
            _NotesFile.setText(JSON.stringify(notesArray, null, 2));
        } catch (e) {
            console.log("Failed to persist notes: " + e.message);
        }
    }

    function formatCurrentDate() {
        let d = new Date();
        let day = String(d.getDate()).padStart(2, '0');
        let month = String(d.getMonth() + 1).padStart(2, '0');
        let year = d.getFullYear();
        let hours = String(d.getHours()).padStart(2, '0');
        let minutes = String(d.getMinutes()).padStart(2, '0');
        return `${day}/${month}/${year} ${hours}:${minutes}`;
    }

    function saveNote(value) {
        const text = value.trim();
        if (text === "") return false;

        let timeStr = formatCurrentDate();
        NotesService.notes.append({ 
            "noteText": text,
            "timestamp": timeStr 
        });
        
        persistNotes();
        return true;
    }

    TextInput {
        id: _ClipboardHelper
        visible: false
    }

    function copyToClipboard(text) {
        _ClipboardHelper.text = text;
        _ClipboardHelper.selectAll();
        _ClipboardHelper.copy();
        NotificationService.push("Copied", "Note copied to clipboard.");
    }

    function deleteNote(index) {
        NotesService.notes.remove(index);
        persistNotes();
    }

    StyledText {
        Layout.topMargin: Constants.padding
        Layout.alignment: Qt.AlignVCenter
        text: "QUICK NOTES"
        color: Constants.spotlight_color_ink_muted
        font.weight: 600
    }

    ContentContainer {
        id: container
        Layout.fillWidth: true
        Layout.preferredHeight: container.implicitHeight
        visible: _NotesFile.loaded

        content: ColumnLayout {
            spacing: Constants.spacing

            // Previously saved texts list view
            ListView {
                id: _ListViewNotes

                Layout.fillWidth: true
                Layout.preferredHeight: root.listViewHeight

                model: NotesService.notes
                clip: true
                spacing: 4

                delegate: StyledBox {
                    id: _NoteItem

                    required property string noteText
                    required property string timestamp
                    required property int index

                    implicitWidth: _ListViewNotes.width
                    implicitHeight: Math.max(root.itemHeight, _NoteContentLayout.implicitHeight + Constants.padding * 3)

                    radius: Constants.radius
                    colors.background: Constants.spotlight_color_background_default
                    colors.border: Qt.alpha(Constants.spotlight_color_border, 0.25)

                    HoverHandler { id: _NoteItemHoverHandler }
                    property alias hovered: _NoteItemHoverHandler.hovered


                    ColumnLayout {
                        id: _NoteContentLayout
                        anchors.fill: parent
                        anchors.margins: Constants.padding * 1.5

                        spacing: Constants.spacing

                        RowLayout {
                            Layout.fillWidth: true
                            Layout.alignment: Qt.AlignTop
                            spacing: Constants.spacing

                            opacity: (_NoteItem.hovered) ? 1 : 0.5
                            Behavior on opacity { NumberAnimation { duration: 250 } }
                            
                            StyledText {
                                Layout.fillWidth: true
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter

                                color: Constants.spotlight_color_ink_muted
                                font.pixelSize: Constants.font_size_sm
                                text: _NoteItem.timestamp
                            }

                            ClickableWithAccent {
                                size: Constants.icon_size / 1.25
                                padding: 0
                                background_color: Constants.color_transparent

                                ink_color_idle: Constants.color_subtext
                                ink_color_active: Constants.color_sky

                                border_width: 0

                                vector: "Select-Document.svg"

                                // text: "COPY"
                                font.pixelSize: Constants.font_size_sm
                                onClicked: root.copyToClipboard(_NoteItem.noteText)
                            }

                            ClickableWithAccent {
                                size: Constants.icon_size / 1.25
                                padding: 0
                                background_color: Constants.color_transparent

                                ink_color_idle: Constants.color_subtext
                                ink_color_active: Constants.color_red

                                border_width: 0
                                
                                vector: "Delete-Document.svg"

                                // text: "DELETE"
                                font.pixelSize: Constants.font_size_sm
                                onClicked: root.deleteNote(_NoteItem.index)
                            }
                        }

                        StyledText {
                            Layout.fillWidth: true
                            horizontalAlignment: Text.AlignLeft
                            verticalAlignment: Text.AlignVCenter
                            wrapMode: Text.Wrap

                            color: Constants.spotlight_color_ink_active
                            text: _NoteItem.noteText
                        }
                    }
                }

                StyledBox {
                    implicitWidth: _ListViewNotes.width
                    implicitHeight: Constants.size + Constants.padding
                    visible: NotesService.notes.count === 0

                    radius: Constants.radius
                    colors.background: Constants.spotlight_color_background_default
                    colors.border: Qt.alpha(Constants.spotlight_color_border, 0.25)

                    StyledText {
                        anchors.centerIn: parent
                        color: Constants.spotlight_color_ink_muted
                        text: "No notes saved yet"
                    }
                }
            }

            // Text editor and save button at the bottom
            RowLayout {
                Layout.fillWidth: true
                spacing: Constants.spacing

                ScrollView {
                    Layout.fillWidth: true
                    Layout.preferredHeight: 90
                    clip: true

                    TextArea {
                        id: _TextAreaNote

                        leftPadding: Constants.padding
                        rightPadding: Constants.padding
                        topPadding: Constants.padding
                        bottomPadding: Constants.padding

                        color: Constants.spotlight_color_ink_active
                        font.pixelSize: Constants.font_size
                        wrapMode: TextArea.Wrap
                        selectByMouse: true

                        placeholderTextColor: Qt.alpha(color, 0.5)
                        placeholderText: "Type a note here... (Press Enter to save)"

                        background: Rectangle {
                            color: _TextAreaNote.activeFocus ? Constants.spotlight_color_background_active 
                            		: Constants.spotlight_color_background_default
                            border.color: Qt.alpha(Constants.spotlight_color_border, _TextAreaNote.activeFocus ? 0.50 : 0.15)
                            radius: Constants.radius
                        }

                        Keys.onPressed: (event) => {
                            if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                if (event.modifiers & Qt.ShiftModifier) {
                                    event.accepted = false;
                                } else {
                                    if (root.saveNote(text)) {
                                        text = "";
                                    }
                                    event.accepted = true;
                                }
                            }
                        }
                    }
                }

                ClickableWithFade {
                    Layout.alignment: Qt.AlignBottom
                    enabled: _TextAreaNote.text.trim().length > 0

                    padding: Constants.padding / 1.5
                    leftPadding: Constants.padding
                    rightPadding: Constants.padding

                    ink_color_active: Constants.color_green
                    ink_color_idle: Constants.color_base
                    muted_color: Constants.color_overlay

                    text: "Save"
                    onClicked: if (root.saveNote(_TextAreaNote.text)) _TextAreaNote.text = "";
                }
            }
        }
    }
}
