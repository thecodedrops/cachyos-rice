pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Services.Pipewire

AudioDeviceList {
    emptyMessage: "No output devices found"
    onDeviceSelected: (node) => { Pipewire.preferredDefaultAudioSink = node; }
}
