pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

import qs.Core.Configurations
import qs.Session.Process

Singleton {
    id: service

    function filterApplications(filterText, showHiddenApps) {
        const query = (filterText || "").toLowerCase().trim();
        const matches = [];

        for (const app of DesktopEntries.applications.values) {
            if (app.noDisplay) continue;

            if (!showHiddenApps && Constants.spotlight_hidden_apps && Constants.spotlight_hidden_apps.includes(app.id)) {
                continue;
            }

            if (query === "" || app.name.toLowerCase().includes(query)) {
                matches.push(app);
            }
        }

        matches.sort((a, b) => a.name.toLowerCase().localeCompare(b.name.toLowerCase()));
        return matches;
    }

    function fetchResourceUsage(appId, callback) {
        if (!appId || !callback) return;

        ProcessRunner.run(
            "Spotlight Resource Usage",
            [Quickshell.shellDir + "/Spotlight/Scripts/GetResourceUsage.sh", appId],
            (e) => {
                if (!e.success || !e.output) return;
                try {
                    callback(JSON.parse(e.output));
                } catch (err) {
                    // Ignore transient parse failures if process output was empty
                }
            }
        );
    }
}
