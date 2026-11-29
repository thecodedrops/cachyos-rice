pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Wayland

import qs.Core.Utils

Singleton {
    id: service

    signal dimRequested(bool idle)
    signal sleepRequested(bool idle)

    readonly property IdleInhibitor idle_inhibitor: IdleInhibitor {
        enabled: Debug._DEBUG_MODE_ ?? false
    }

    // 60 Seconds Dim
    IdleMonitor {
        timeout: 60
        enabled: !service.idle_inhibitor.enabled
        onIsIdleChanged: service.dimRequested(isIdle)
    }

    // 3600 Seconds Sleep
    IdleMonitor {
        timeout: 60 * 60
        enabled: !service.idle_inhibitor.enabled
        onIsIdleChanged: service.sleepRequested(isIdle)
    }
}
