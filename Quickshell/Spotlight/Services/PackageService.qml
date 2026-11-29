pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell

import qs.Core.Configurations
import qs.Session.Process
import qs.Core.Utilities

Singleton {
    id: service

    property bool scanning: false
    property bool inspecting: false
    property bool extracting: false

    function getPackageName(path) {
        return path.substring(path.lastIndexOf("/") + 1);
    }

    function isAppImage(path) {
        return path.toLowerCase().endsWith(".appimage");
    }

    function isTarball(path) {
        const lower = path.toLowerCase();
        return lower.endsWith(".tar") || lower.endsWith(".tar.gz") || lower.endsWith(".tgz")
            || lower.endsWith(".tar.bz2") || lower.endsWith(".tbz2") || lower.endsWith(".tar.xz");
    }

    function getDefaultFolderName(path) {
        let name = getPackageName(path);
        if (isAppImage(path)) name = name.substring(0, name.length - 9);
        return name;
    }

    function scanPackages(scanDir, callback) {
        if (service.scanning) return;
        service.scanning = true;

        ProcessRunner.execute(
            ["sh", `${Quickshell.shellDir}/Spotlight/Scripts/ExtractPackage.sh`, "--scan", scanDir],
            (res) => {
                service.scanning = false;
                if (!res.success) {
                    Debug.log(["Wizard", "Package", "Folder Scanning"], `Folder scanning failed: ${res.error}`);
                    if (callback) callback([]);
                    return;
                }

                const lines = res.output ? res.output.split("\n") : [];
                const items = [];
                for (const line of lines) {
                    const p = line.trim();
                    if (p !== "") items.push({ path: p });
                }
                if (callback) callback(items);
            }
        );
    }

    function inspectTarball(packagePath, callback) {
        if (service.inspecting || !packagePath) return;
        service.inspecting = true;

        ProcessRunner.execute(["tar", "-tf", packagePath], (res) => {
            service.inspecting = false;
            if (!res.success) {
                Debug.log(["Wizard", "Tarball", "Inspection"], `Tarball inspection failed: ${res.error}`);
                if (callback) callback(false, []);
                return;
            }

            const lines = res.output ? res.output.split("\n") : [];
            const directories = new Set();
            for (const line of lines) {
                const parts = line.split("/");
                if (parts.length > 0 && parts[0] !== "") {
                    directories.add(parts[0]);
                }
            }

            const folders = [];
            for (const dir of directories) folders.push({ name: dir });
            if (callback) callback(true, folders);
        });
    }

    function extractPackage(options, callback) {
        if (service.extracting) return;

        const isAppImg = isAppImage(options.packagePath);
        if (!options.packagePath || !options.destinationPath) return;
        if (!isAppImg && !options.packageDirectory) return;

        const args = [
            "sh", `${Quickshell.shellDir}/Spotlight/Scripts/ExtractPackage.sh`,
            "--package", options.packagePath,
            "--destination", options.destinationPath,
            "--type", isAppImg ? "appimage" : "tarball"
        ];

        if (!isAppImg) {
            args.push("--folder", options.packageDirectory);
        }

        if (Constants.package_extraction_delete_originals) {
            args.push("--delete");
        }

        service.extracting = true;
        ProcessRunner.execute(args, (res) => {
            service.extracting = false;
            if (!res.success) {
                Debug.log(["Wizard", "Package", "Extraction"], `Failed: ${res.error}`);
                if (callback) callback(false);
                return;
            }

            Debug.log(["Wizard", "Package", "Extraction"], `Completed:\n${res.output}`);
            if (callback) callback(true);
        });
    }
}
