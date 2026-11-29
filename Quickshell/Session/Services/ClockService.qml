pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

Singleton {
    id: service
    readonly property SystemClock clock: SystemClock { precision: SystemClock.Minutes }
}
