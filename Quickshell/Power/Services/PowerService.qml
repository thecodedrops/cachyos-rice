pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

import qs.Core.Utilities

Singleton {
    id: service

    function shutdown() {
        Debug.log(["Power Service"], "Executing System Action: poweroff");
        Quickshell.execDetached({ command: ["systemctl", "poweroff"] });
    }

    function reboot() {
        Debug.log(["Power Service"], "Executing System Action: reboot");
        Quickshell.execDetached({ command: ["systemctl", "reboot"] });
    }

    function suspend() {
        Debug.log(["Power Service"], "Executing System Action: suspend");
        Quickshell.execDetached({ command: ["systemctl", "suspend"] });
    }

    function logout() {
        Debug.log(["Power Service"], "Executing System Action: logout");
        Quickshell.execDetached({ command: ["loginctl", "kill-session", Quickshell.env("XDG_SESSION_ID")] });
    }
}
