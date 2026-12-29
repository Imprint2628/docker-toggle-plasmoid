import QtQuick
import org.kde.plasma.plasma5support as P5Support

// Runs docker commands and keeps the list of containers.
P5Support.DataSource {
    id: docker
    engine: "executable"

    readonly property string listCommand: "docker ps -a --format '{{.Names}} {{.State}}'"
    property var states: ({})   // name -> state
    property bool loaded: false
    property string listError: ""
    property string actionError: ""
    property bool busy: false

    function refresh() { connectSource(listCommand) }

    function toggle(action, name) {
        busy = true
        actionError = ""
        // Quoted so a hand-edited config value cannot inject shell commands.
        connectSource("docker " + action + " -- '" + name.replace(/'/g, "'\\''") + "'")
    }

    onNewData: (source, data) => {
        disconnectSource(source)
        const ok = data["exit code"] === 0
        const error = ok ? "" : (data.stderr.trim() || "docker failed with exit code " + data["exit code"])
        if (source === listCommand) {
            const found = {}
            if (ok) {
                for (const line of data.stdout.split("\n")) {
                    const [name, state] = line.split(" ")
                    if (name) found[name] = state
                }
            }
            states = found
            listError = error
            loaded = true
        } else {
            actionError = error
            busy = false
            refresh()
        }
    }

    Component.onCompleted: refresh()
}
