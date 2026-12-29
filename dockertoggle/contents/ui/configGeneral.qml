import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami

KCM.SimpleKCM {
    id: page
    property string cfg_containerName
    property string cfg_containerNameDefault

    Docker { id: docker }

    Kirigami.FormLayout {
        QQC2.ComboBox {
            Kirigami.FormData.label: "Container:"
            // Keep the saved name listed even if that container is currently gone.
            model: {
                const names = Object.keys(docker.states)
                if (page.cfg_containerName && !names.includes(page.cfg_containerName))
                    names.push(page.cfg_containerName)
                return names.sort()
            }
            currentIndex: model.indexOf(page.cfg_containerName)
            displayText: currentIndex < 0 ? "Select a container" : currentText
            onActivated: page.cfg_containerName = currentText
        }
        QQC2.Button {
            text: "Refresh list"
            icon.name: "view-refresh"
            onClicked: docker.refresh()
        }
        QQC2.Label {
            visible: text !== ""
            textFormat: Text.PlainText
            text: docker.listError || (docker.loaded && Object.keys(docker.states).length === 0 ? "No containers found" : "")
        }
    }
}
