pragma ComponentBehavior: Bound

import QtQuick
import Quickshell.Wayland

WlSessionLock {
    id: lock
    locked: false
    LockSurface { 
        context: LockContext { 
            onUnlocked: lock.locked = false 
        }
    }
}