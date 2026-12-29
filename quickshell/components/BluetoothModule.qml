import QtQuick
import Quickshell
import Quickshell.Bluetooth
import ".."

BarModule {
    id: root

    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property int connectedCount: {
        const devices = Bluetooth.devices.values
        let count = 0
        for (let i = 0; i < devices.length; i++) {
            if (devices[i] && devices[i].connected)
                count++
        }
        return count
    }

    readonly property bool isEnabled: adapter !== null && adapter.enabled

    visible: adapter !== null
    tooltipText: "Devices connected: " + connectedCount

    onClicked: button => {
        if (button === Qt.LeftButton) {
            Quickshell.execDetached([
                "sh", "-c",
                "if command -v bluetui >/dev/null 2>&1; then exec ghostty -e bluetui; " +
                "elif [ -x \"$HOME/.cargo/bin/bluetui\" ]; then exec ghostty -e \"$HOME/.cargo/bin/bluetui\"; " +
                "else exec blueman-manager; fi"
            ])
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: {
            if (!root.isEnabled)
                return "\udb80\udcb2"
            if (root.connectedCount > 0)
                return "\udb80\udcb1"
            return "\uf294 ON"
        }
        color: root.isEnabled ? Theme.white : Theme.brblk
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
