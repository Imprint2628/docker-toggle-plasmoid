import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.components as PC3
import org.kde.kirigami as Kirigami

PlasmoidItem {
    id: root

    readonly property string name: Plasmoid.configuration.containerName
    readonly property string state_: docker.states[name] || ""
    // These states all need "docker stop" rather than "docker start".
    readonly property bool running: ["running", "restarting", "paused"].includes(state_)
    readonly property string statusText: {
        if (!name) return "No container selected"
        if (docker.busy) return "Working…"
        if (docker.listError) return "Docker unavailable"
        if (!docker.loaded) return "Checking…"
        return state_ ? name + " is " + state_ : name + " not found"
    }

    preferredRepresentation: compactRepresentation
    toolTipMainText: "Docker Container Toggle"
    toolTipSubText: statusText
    onExpandedChanged: if (expanded) { docker.actionError = ""; docker.refresh() }

    Docker { id: docker }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: docker.refresh()
    }

    compactRepresentation: MouseArea {
        Accessible.role: Accessible.Button
        Accessible.name: root.statusText
        Accessible.onPressAction: root.expanded = !root.expanded
        onClicked: root.expanded = !root.expanded

        Item {
            anchors.fill: parent

            // Image, not Kirigami.Icon: the latter stretches this wide logo into a square.
            Image {
                anchors.fill: parent
                fillMode: Image.PreserveAspectFit
                sourceSize: Qt.size(width, height)
                // Docker's approved colourways: Ether (dark) on light panels, Zero (light) on dark.
                source: Qt.resolvedUrl(Kirigami.Theme.textColor.hslLightness > 0.5
                                       ? "../icons/symbol-zero.svg" : "../icons/symbol-ether.svg")
            }

            Rectangle {
                anchors.right: parent.right
                anchors.bottom: parent.bottom
                width: parent.width * 0.4
                height: width
                radius: width / 2
                color: docker.busy ? Kirigami.Theme.neutralTextColor
                     : root.running ? Kirigami.Theme.positiveTextColor
                     : root.state_ ? Kirigami.Theme.disabledTextColor
                     : Kirigami.Theme.negativeTextColor
            }
        }
    }

    fullRepresentation: ColumnLayout {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 16
        Layout.minimumHeight: Kirigami.Units.gridUnit * 8
        Layout.preferredWidth: Layout.minimumWidth
        Layout.preferredHeight: Layout.minimumHeight

        PC3.Label {
            Layout.fillWidth: true
            Layout.fillHeight: true
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            wrapMode: Text.Wrap
            textFormat: Text.PlainText
            text: {
                const problem = docker.actionError || docker.listError
                if (problem) return problem
                if (!docker.busy && root.state_)
                    return root.statusText + ".\nAre you sure you want to " + (root.running ? "stop" : "start") + " it?"
                return root.statusText
            }
        }

        PC3.BusyIndicator {
            Layout.alignment: Qt.AlignHCenter
            visible: docker.busy
        }

        RowLayout {
            Layout.alignment: Qt.AlignHCenter

            PC3.Button {
                visible: root.state_ !== "" && !docker.busy
                text: root.running ? "Yes, stop" : "Yes, start"
                icon.name: root.running ? "media-playback-stop" : "media-playback-start"
                onClicked: docker.toggle(root.running ? "stop" : "start", root.name)
            }
            PC3.Button {
                visible: !root.name
                text: "Configure…"
                icon.name: "configure"
                onClicked: Plasmoid.internalAction("configure").trigger()
            }
            PC3.Button {
                text: "Cancel"
                icon.name: "dialog-cancel"
                onClicked: root.expanded = false
            }
        }
    }
}
