pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

import qs.Session.Process
import qs.Core.Utilities

Singleton {
    id: root

    function clients(callback, error) {
        if (!callback) return;

        ProcessRunner.execute(["mmsg", "get", "all-clients"], (e) => {
            const results = JSON.parse(e?.output?.trim() || "{}");
            const clients = results.clients || [];
            callback(clients);
        });
    }

    function current_monitor(callback) {
        if (!callback) return false;

        ProcessRunner.execute(["mmsg", "get", "last_open_surface"], (e) => {
            // E.g. {"monitor":"eDP-1","last_open_surface":"quickshell"}
            const result = JSON.parse(e?.output?.trim());
            callback(result ?? null);
        });
    }

    function sleep_monitor(name) {
        if (!name) return;

        Debug.log(["Mango IPC", "Monitor"], "Sleep", name);
        ProcessRunner.execute(["mmsg", "dispatch", "sleep_monitor,", name]);
    }

    function wake_monitor(name) {
        if (!name) return;

        Debug.log(["Mango IPC", "Monitor"], "Wake", name);
        ProcessRunner.execute(["mmsg", "dispatch", "wakeup_monitor,", name]);
    }

    function dispatch(args) {
        if (!args || args.length === 0) return;
        ProcessRunner.execute(["mmsg", "dispatch", ...args]);
    }
}
