pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects

import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Polkit
import Quickshell.Services.UPower

import qs.Core.Config
import qs.Core.Events
import qs.Core.IPC
import qs.Core.Utils
import qs.Audio.Services
import qs.Battery.Services
import qs.Console.Views
import qs.Display.Services
import qs.Notifications.Views
import qs.OSD.Views
import qs.Polkit.Views
import qs.Session.Services
import qs.Session.Views

ShellRoot {
    id: shell

    Process {
        id: _ProcessWallpaperProvider
        running: true
        command: ["swaybg", "-i", Debug.uri(Constants.system_wallpaper_path), "-m", "fill"]
    }

    IpcHandler {
        target: "console"
        function toggle() {
            MangoIPCService.current_monitor((e) => {
                const targetscreen = Quickshell.screens.find((s) => s.name === e.monitor);
                if (!targetscreen) return false;
                EventOrchestrator.consoleToggleEvent(targetscreen);
            });
        }

        function screencapture() {
            EventOrchestrator.osdTriggerEvent(EventOrchestrator._SCREEN_CAPTURE_EVENT, true, null);
        }

        function lock() {
            lock.locked = true;
        }
    }

    Variants {
        model: Quickshell.screens

        delegate: Scope {
            id: scope

            required property ShellScreen modelData
            readonly property ShellScreen screen: modelData

            property bool osd_active: false
            property bool console_open: false

            // OSD Overlay Lifecycle
            Connections {
                target: EventOrchestrator

                function onOsdTriggerEvent() { scope.osd_active = true; }
                function onOsdDismissCompleted() { scope.osd_active = false; gc(); }

                // --- Console Events ---
                function onConsoleToggleEvent(targetscreen) {
                    if (scope.console_open) {
                        Debug.log([targetscreen.name, "Console"], "Event: Closing");
                        EventOrchestrator.consoleDismissContentEvent();
                        return;
                    }

                    if (targetscreen === scope.screen) {
                        Debug.log([targetscreen.name, "Console"], "Event: Opening");
                        scope.console_open = true;
                    }
                }

                function onConsoleCloseCompleted(targetscreen) {
                    if (targetscreen === scope.screen) {
                        Debug.log([targetscreen.name, "Console"], "Event: Closed");
                        scope.console_open = false;
                        gc();
                    }
                }
            }

            ToastPanelWindow { screen: scope.screen; visible: scope.osd_active }
            NotificationPanelWindow { screen: scope.screen }
            PolkitPanelWindow { screen: scope.screen }

            // --- Desktop Background Clock ---
            DesktopDateWidget { screen: scope.screen }

            // --- Central Console Loader ---
            LazyLoader {
                activeAsync: scope.console_open
                ControlPanelWindow {
                    screen: scope.modelData
                }
            }
        }
    }

    Scope {
        id: systemEvents

        property int cached_brightness: -1
        readonly property bool brightness_is_cached: cached_brightness > -1
        readonly property int low_brightness_level: 0

        Connections {
            target: Quickshell
            function onScreensChanged() {
                DisplayService.diff((previous, current) => {
                    EventOrchestrator.osdTriggerEvent(EventOrchestrator._DISPLAY_CHANGE_EVENT, false, { previous, current });
                });
            }

            Component.onCompleted: DisplayService.init()
        }

        // Audio change listeners
        Connections {
            target: PipewireService.defaultSink?.audio ?? null

            function onVolumeChanged() {
                EventOrchestrator.osdTriggerEvent(EventOrchestrator._VOLUME_CHANGE_EVENT, false, null);
            }

            function onMutedChanged() {
                EventOrchestrator.osdTriggerEvent(EventOrchestrator._VOLUME_CHANGE_EVENT, false, null);
            }
        }

        Connections {
            target: BacklightService

            function onBrightnessChanged() {
                EventOrchestrator.osdTriggerEvent(EventOrchestrator._BACKLIGHT_CHANGE_EVENT, false, null);
            }
        }

        // Idle monitor reactions (kept decoupled from Session/IdleService)
        Connections {
            target: IdleService

            function onDimRequested(isIdle) {
                Debug.log(["Idle Monitor"], isIdle
                    ? `Lowering brightness to ${systemEvents.low_brightness_level}%`
                    : `Restoring brightness to ${systemEvents.cached_brightness}%`);

                if (isIdle) {
                    systemEvents.cached_brightness = systemEvents.brightness_is_cached
                        ? systemEvents.cached_brightness
                        : BacklightService.brightness;
                    BacklightService.set(systemEvents.low_brightness_level);
                } else {
                    BacklightService.set(systemEvents.cached_brightness);
                    systemEvents.cached_brightness = -1;
                }
            }

            function onSleepRequested(isIdle) {
                Debug.log(["Idle Monitor"], isIdle ? "Sleeping monitors" : "Waking Monitors");

                if (isIdle) {
                    Quickshell.screens.map((e) => MangoIPCService.sleep_monitor(e.name));
                } else {
                    Quickshell.screens.map((e) => MangoIPCService.wake_monitor(e.name));
                }
            }
        }

        // Native Quickshell Polkit Agent backend
        PolkitAgent {
            id: agent
            onIsActiveChanged: {
                if (agent.isActive) EventOrchestrator.polkitEvent(agent);
            }
        }
    }

    BatteryMonitor { device: UPower.displayDevice }

    LockContext {
        id: lockContext
        onUnlocked: lock.locked = false
    }

    Connections {
        target: EventOrchestrator
        function onLockDevice() {
            lock.locked = true;
        }
    }

    WlSessionLock {
        id: lock
        locked: false

        LockSurface { context: lockContext }
    }
}
