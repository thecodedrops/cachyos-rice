pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: service

    // qmllint disable
    readonly property BluetoothAdapter adapter: Bluetooth.defaultAdapter
    readonly property bool enabled: adapter?.enabled ?? false
    readonly property bool discovering: adapter?.discovering ?? false
    readonly property int deviceCount: adapter?.devices?.values.length ?? 0
    // qmllint enable

    readonly property real discoveryProgress: 1.0 - (_discoveryTimeout.remaining / _discoveryTimeout.interval)

    function toggleDiscovery() {
        if (!adapter) return;
        adapter.discovering = !adapter.discovering;
    }

    function togglePower() {
        if (!adapter) return;
        adapter.discovering = false;
        adapter.enabled = !adapter.enabled;
    }

    function forget(device) {
        if (!device) return;
        device.forget();
    }

    function disconnect(device) {
        if (!device) return;
        device.disconnect();
    }

    function connect(device) {
        if (!device) return;
        device.connect();
    }

    function cancelPair(device) {
        if (!device) return;
        device.cancelPair();
    }

    function pair(device) {
        if (!device) return;
        device.trusted = true;
        const addr = device.address ?? "";
        if (!addr) return;

        Quickshell.execDetached([
            "foot", "sh", "-c",
            `(echo 'agent on'; echo 'default-agent'; echo 'pair ${addr}'; cat) | bluetoothctl`
        ]);
    }

    function handlePrimaryAction(device) {
        if (!device) return;
        if (device.pairing) cancelPair(device);
        else if (device.connected) disconnect(device);
        else if (device.paired) connect(device);
        else pair(device);
    }

    Timer {
        id: _discoveryTimeout

        property real starttime: -1
        readonly property int remaining: (running && starttime > 0)
            ? Math.max(0, interval - (_timeoutTick.now - starttime))
            : interval

        interval: 10000
        running: service.discovering

        onTriggered: if (service.adapter) service.adapter.discovering = false
        onRunningChanged: starttime = running ? Date.now() : -1
    }

    Timer {
        id: _timeoutTick

        property real now: Date.now()
        interval: 50
        running: _discoveryTimeout.running
        repeat: true
        onTriggered: now = Date.now()
    }
}
