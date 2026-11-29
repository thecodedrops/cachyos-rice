pragma ComponentBehavior: Bound
pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io

import qs.Core.Utilities

Singleton {
    id: runner

    property var threads: []

    function execute(args, callback) {
        const p = _shell.createObject(runner, {
            "command": args,
            "callback": callback
        });

        threads.push(p);
        p.running = true;
        return p;
    }

    function run(category, args, callback) {
        const p = _shell.createObject(runner, {
            "category": category,
            "command": args,
            "callback": callback
        });

        threads.push(p);
        p.running = true;
        return p;
    }

    Component {
        id: _shell

        Process {
            id: thread
            property string category: ""
            property var callback: null

            readonly property alias _stdoutCollector: stdoutColl
            readonly property alias _stderrCollector: stderrColl

            stdout: StdioCollector { id: stdoutColl }
            stderr: StdioCollector { id: stderrColl }

            onRunningChanged: {
                if (running) return;

                if (runner) {
                    const idx = runner.threads.indexOf(thread);
                    if (idx >= 0) {
                        runner.threads.splice(idx, 1);
                    }
                }

                const log = _stdoutCollector.text.trim();
                const err = _stderrCollector.text.trim();

                if (err.length > 0) {
                    Debug.log([category], err);
                }

                if (callback) {
                    const result = {
                        success: !(err && err.length > 0),
                        output: log,
                        error: err
                    };
                    callback(result);
                }

                thread.destroy();
            }
        }
    }

    Component.onDestruction: {
        for (let p of threads) {
            if (p) {
                p.running = false;
                p.destroy();
            }
        }
        threads = [];
    }
}
