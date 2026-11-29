pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick

import Quickshell
import Quickshell.Io
import Quickshell.Services.Notifications

import qs.Core.Utilities

Singleton {
    property alias notifications: _NotificationServer.trackedNotifications

    NotificationServer {
        id: _NotificationServer

        bodySupported: true
        bodyMarkupSupported: true
        actionsSupported: true
        imageSupported: true

        onNotification: (e) => {
            e.tracked = true;
            Debug.log(["Notification"], "Received", e.appName, "| ID:", e.id);
        }
    }

    function push(title, body = null) { notification_process.send(title, body); }

    function target(clients, notification) {
        if (!notification || !Array.isArray(clients) || clients.length === 0) return null;

        const hints = notification.hints || {};

        const normalize = (str) => {
            if (!str || typeof str !== "string") return "";
            return str
                .trim()
                .replace(/^.*[\\\/]/, "")
                .replace(/\.(desktop|png|svg|xpm)$/i, "")
                .toLowerCase();
        };

        // PASS 1: Strict PID Match
        const pid = hints["sender-pid"] ?? hints["pid"];
        if (pid) {
            const pidMatch = clients.find((c) => c.pid === pid);
            if (pidMatch) {
                Debug.log(["Notification", "Action"], "Found target client with PID:", pid);
                return pidMatch;
            }
        }

        // PASS 2: Exact App Identifier Match
        const candidateList = [
            hints["desktop-entry"],
            notification.desktopEntry,
            notification.appIcon,
            notification.appName
        ];

        const candidates = [...new Set(candidateList.map(normalize).filter((c) => c.length > 0))];

        for (const cand of candidates) {
            const exactAppIdMatch = clients.find((c) => normalize(c.appid) === cand);
            if (exactAppIdMatch) {
                Debug.log(["Notification", "Action"], "Found target client with App ID:", cand);
                return exactAppIdMatch;
            }
        }

        // PASS 3: Partial / Cross-Inclusion Match
        for (const cand of candidates) {
            if (cand.length < 3) continue;

            const partialAppIdMatch = clients.find((c) => {
                const appId = normalize(c.appid);
                if (!appId) return false;
                return appId.includes(cand) || cand.includes(appId);
            });

            if (partialAppIdMatch) {
                Debug.log(["Notification", "Action"], "Found target client with partial App ID match:", cand);
                return partialAppIdMatch;
            }
        }

        // PASS 4: Window Title Match
        const summary = (notification.summary || "").toLowerCase().trim();
        if (summary.length > 2) {
            const partialTitleMatch = clients.find((c) => (c.title || "").toLowerCase().includes(summary));
            if (partialTitleMatch) {
                Debug.log(["Notification", "Action"], "Found target client with partial title match:", summary);
                return partialTitleMatch;
            }
        }

        return null;
    }

    Process {
        id: notification_process
        function send(title, body) {
            command = [
                "notify-send",
                "-u", "critical",
                "-a", title,
                ...(body ? [body] : [])
            ];
            running = true;
        }
    }
}
