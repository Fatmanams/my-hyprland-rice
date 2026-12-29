pragma ComponentBehavior: Bound
import QtQuick
import Quickshell.Hyprland
import ".."

Row {
    id: root
    spacing: 0
    height: Theme.barHeight

    readonly property var workspaceIds: {
        const ids = new Set([1, 2, 3, 4, 5])
        const values = Hyprland.workspaces.values
        for (let i = 0; i < values.length; i++) {
            const ws = values[i]
            if (ws && ws.id > 0)
                ids.add(ws.id)
        }
        return Array.from(ids).sort((a, b) => a - b)
    }

    function workspaceForId(wsId) {
        const values = Hyprland.workspaces.values
        for (let i = 0; i < values.length; i++) {
            const ws = values[i]
            if (ws && ws.id === wsId)
                return ws
        }
        return null
    }

    Repeater {
        model: root.workspaceIds

        delegate: Rectangle {
            id: wsButton
            required property int modelData

            readonly property var workspace: root.workspaceForId(modelData)
            readonly property bool isActive: Hyprland.focusedWorkspace?.id === modelData
            readonly property bool isEmpty: workspace === null || (workspace.toplevels?.values?.length ?? 0) === 0
            readonly property bool isUrgent: workspace !== null && workspace.urgent

            width: Math.max(20, wsLabel.implicitWidth + 8)
            height: root.height
            color: isUrgent ? Theme.red : "transparent"

            Text {
                id: wsLabel
                anchors.centerIn: parent
                text: wsButton.modelData <= 9 ? String(wsButton.modelData) : "\uea71"
                color: wsButton.isActive
                    ? Theme.cyn
                    : wsButton.isEmpty
                        ? Theme.white
                        : Theme.cyn
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                font.bold: Theme.fontBold
            }

            Rectangle {
                anchors {
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                }
                height: wsArea.containsMouse ? 3 : 2
                color: wsArea.containsMouse
                    ? Theme.white
                    : wsButton.isActive
                        ? Theme.mag
                        : wsButton.isUrgent
                            ? Theme.red
                            : Theme.bg
            }

            MouseArea {
                id: wsArea
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    if (wsButton.workspace)
                        wsButton.workspace.activate()
                    else
                        Hyprland.dispatch("workspace " + wsButton.modelData)
                }
            }
        }
    }
}
