pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Networking

import qs.Session.Process

Singleton {
    id: root
    property var channels: ({})
    property var savedConnections: []
    property bool isLoadingSaved: false

    // --- Hardwired / Ethernet Adapters ---
    readonly property var wiredDevices: Networking.devices.values.filter(
        device => device.type === DeviceType.Wired
    ) ?? []

    readonly property var activeWiredDevice: wiredDevices.find(
        device => device.state === ConnectionState.Connected
    )

    // --- Wireless / Wi-Fi Adapters ---
    readonly property var wirelessDevices: Networking.devices.values.filter(
        device => device.type === DeviceType.Wifi
    ) ?? []

    readonly property var activeWirelessDevice: wirelessDevices.find(
        device => device.state === ConnectionState.Connected
    )

    // --- High-Level Global States ---
    readonly property bool isConnected: activeWiredDevice !== undefined || activeWirelessDevice !== undefined

    readonly property var activeNetwork: {
        if (activeWiredDevice) {
            return activeWiredDevice.networks.values.find(net => net.connected);
        }
        if (activeWirelessDevice) {
            return activeWirelessDevice.networks.values.find(net => net.connected);
        }
        return null;
    }

    Component.onCompleted: root.refreshChannels()

    Connections {
        target: Networking.devices
        function onValuesChanged() { root.refreshChannels(); }
    }

    function refreshChannels() {
        ProcessRunner.execute(["sh", "-c", "nmcli -t -f SSID,FREQ dev wifi list"], (e) => {
            const lines = (e.output || "").split("\n");
            const networkMap = {};

            for (let i = 0; i < lines.length; i++) {
                const line = lines[i].trim();
                if (!line) continue;

                const parts = line.split(":");
                if (parts.length < 2) continue;

                const ssid = parts[0].trim();
                const freqStr = parts[1].trim();
                const rawMHz = parseInt(freqStr.replace(/[^0-9]/g, "")) || 0;

                if (ssid !== "" && rawMHz > 0) {
                    const ghz = parseFloat((rawMHz / 1000).toFixed(2));
                    if (!networkMap[ssid]) {
                        networkMap[ssid] = ghz;
                    }
                }
            }

            root.channels = networkMap;
        });
    }

    function loadSavedConnections() {
        if (root.isLoadingSaved) return;
        root.isLoadingSaved = true;

        ProcessRunner.execute(["sh", "-c", "nmcli -t -f NAME,UUID,TYPE,DEVICE connection show"], (e) => {
            const lines = (e.output || "").split("\n");
            const inactiveNetworks = [];

            for (let i = 0; i < lines.length; i++) {
                const line = lines[i].trim();
                if (!line) continue;

                const parts = line.split(":");
                if (parts.length < 4) continue;

                const name = parts[0].trim().replace(/\\:/g, ":");
                const uuid = parts[1].trim();
                const type = parts[2].trim();
                const device = parts[3].trim();

                if ((!device || device === "--") && name && uuid) {
                    inactiveNetworks.push({
                        name: name,
                        uuid: uuid,
                        type: type
                    });
                }
            }

            root.savedConnections = inactiveNetworks;
            root.isLoadingSaved = false;
        });
    }

    function forgetSavedConnection(uuid) {
        if (!uuid) return;

        ProcessRunner.execute(["nmcli", "connection", "delete", "uuid", uuid], (e) => {
            if (e.success) root.loadSavedConnections();
        });
    }

    function scramble(_ssid) {
        if (!_ssid) return "Hidden Network";

        const adjectives = [
            "Quiet", "Brisk", "Silent", "Velvet", "Golden",
            "Silver", "Cozy", "Rustic", "Bright", "Shadow",
            "Amber", "Copper", "Frozen", "Wandering", "Cosmic"
        ];

        const nouns = [
            "Pond", "Harbor", "Meadow", "Summit", "Forest",
            "Valley", "Breeze", "Canyon", "Haven", "Orchard",
            "Ridge", "Stream", "Glade", "Beacon", "Pinnacle"
        ];

        const timeBlock = Math.floor(Date.now() / 900000);
        const nearest15MinTimestamp = timeBlock * 900000;
        const key = `${_ssid}_${nearest15MinTimestamp}`;

        let hash = 0;
        for (let i = 0; i < key.length; i++) {
            hash = (hash << 5) - hash + key.charCodeAt(i);
            hash |= 0;
        }

        const adj = adjectives[Math.abs(hash) % adjectives.length];
        const noun = nouns[Math.abs(hash >> 3) % nouns.length];

        return `${adj} ${noun}`;
    }
}
