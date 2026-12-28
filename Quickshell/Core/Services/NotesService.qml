pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    property alias notes: _NotesList

    ListModel {
        id: _NotesList
    }
}