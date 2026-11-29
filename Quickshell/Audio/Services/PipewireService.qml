pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Services.Pipewire

Singleton {
    id: root
    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.preferredDefaultAudioSink, ...Pipewire.nodes.values]
    }

    function _sortNodes(list) {
        return list.slice().sort((a, b) => {
            const nameA = a.description ?? a.name ?? "";
            const nameB = b.description ?? b.name ?? "";
            const sortName = nameA.localeCompare(nameB);
            if (sortName !== 0) return sortName;
            return a.id - b.id;
        });
    }

    readonly property PwNode defaultSink: Pipewire.defaultAudioSink ?? null
    readonly property var audioSinks: Pipewire.nodes.values.filter((node) => node.isSink && !node.isStream)
    readonly property var sortedAudioSinks: _sortNodes(audioSinks)

    readonly property var audioStreams: Pipewire.nodes.values.filter((node) => !node.isSink && node.isStream)
    readonly property var sortedAudioStreams: _sortNodes(audioStreams)

    readonly property PwNode defaultMicrophone: Pipewire.defaultAudioSource ?? null
    readonly property var connectedMicrophones: Pipewire.nodes.values
        .filter(node => node.ready && !node.name.includes(".monitor") && node.properties["media.class"] === "Audio/Source")
        .map((node) => {
            const enrichedNode = {
                node: node,
                plugged: true
            };

            // --- Hardware Verification Layer ---
            // Clear out the phantom ALC257 analog jack clone
            if (node.properties["device.api"] === "alsa") {
                const alsaId = node.properties["alsa.id"] || "";
                const alsaPath = node.properties["api.alsa.path"] || "";
                const deviceBus = node.properties["device.bus"] || "";

                if (deviceBus === "pci") {
                    if (alsaId === "Generic_1" && !alsaPath.includes("acp")) {
                        enrichedNode.plugged = false;
                        return enrichedNode;
                    }
                }
            }

            // Bluetooth validation
            if (node.properties["device.api"] === "bluez5" && node.properties["device.bluetooth.connected"] !== "true") {
                enrichedNode.plugged = false;
                return enrichedNode;
            }

            return enrichedNode;
        })
        .sort((a, b) => {
            const nameA = a.node.description ?? a.node.name ?? "";
            const nameB = b.node.description ?? b.node.name ?? "";
            const sortName = nameA.localeCompare(nameB);
            if (sortName !== 0) return sortName;
            return a.node.id - b.node.id;
        })
}
