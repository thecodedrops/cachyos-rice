pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire

AudioDeviceList {
    emptyMessage: "No input devices found"
    onDeviceSelected: (node) => { Pipewire.preferredDefaultAudioSource = node; }
}
