import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Networking
import ".."

BarModule {
    id: root

    readonly property var wifiIcons: ["\udb82\udd2f", "\udb82\udd1f", "\udb82\udd22", "\udb82\udd25", "\udb82\udd28"]

    property string downRate: "0 B/s"
    property string upRate: "0 B/s"
    property real lastRx: -1
    property real lastTx: -1
    property string activeIface: ""

    readonly property var connectedDevice: {
        const devices = Networking.devices.values
        for (let i = 0; i < devices.length; i++) {
            const dev = devices[i]
            if (dev && dev.connected && dev.type === DeviceType.Wired)
                return dev
        }
        for (let i = 0; i < devices.length; i++) {
            const dev = devices[i]
            if (dev && dev.connected && dev.type === DeviceType.Wifi)
                return dev
        }
        return null
    }

    readonly property var activeWifiNetwork: {
        if (!connectedDevice || connectedDevice.type !== DeviceType.Wifi)
            return null
        const nets = connectedDevice.networks.values
        for (let i = 0; i < nets.length; i++) {
            if (nets[i] && nets[i].connected)
                return nets[i]
        }
        return null
    }

    readonly property bool isConnected: connectedDevice !== null
    readonly property bool isWifi: connectedDevice !== null && connectedDevice.type === DeviceType.Wifi
    readonly property int wifiStrength: {
        if (!activeWifiNetwork || activeWifiNetwork.signalStrength === undefined)
            return 0
        const s = Number(activeWifiNetwork.signalStrength)
        return isNaN(s) ? 0 : Math.max(0, Math.min(100, Math.round(s * 100)))
    }

    readonly property string iconText: {
        if (!isConnected)
            return "\udb82\udd2e"
        if (!isWifi)
            return "\udb80\udc02"
        const idx = Math.min(wifiIcons.length - 1, Math.floor(wifiStrength / 20))
        return wifiIcons[idx]
    }

    backgroundColor: isConnected ? "transparent" : Theme.red
    tooltipText: {
        if (!isConnected)
            return "Disconnected"
        if (isWifi) {
            const essid = activeWifiNetwork ? activeWifiNetwork.name : connectedDevice.name
            return essid + " (" + wifiStrength + "%) \uf019 " + downRate + " \uf093 " + upRate
        }
        return connectedDevice.name + "  \u21e3" + downRate + "  \u21e1" + upRate
    }

    function formatBytes(bps) {
        if (bps >= 1024 * 1024)
            return (bps / (1024 * 1024)).toFixed(1) + " MiB/s"
        if (bps >= 1024)
            return (bps / 1024).toFixed(1) + " KiB/s"
        return Math.round(bps) + " B/s"
    }

    Process {
        id: netDevProc
        command: ["cat", "/proc/net/dev"]
        stdout: StdioCollector {
            onStreamFinished: {
                const iface = root.connectedDevice ? root.connectedDevice.name : ""
                if (iface === "") {
                    root.lastRx = -1
                    root.lastTx = -1
                    root.activeIface = ""
                    root.downRate = "0 B/s"
                    root.upRate = "0 B/s"
                    return
                }
                const lines = text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i].trim()
                    if (!line.startsWith(iface + ":"))
                        continue
                    const parts = line.slice(iface.length + 1).trim().split(/\s+/)
                    if (parts.length < 9)
                        return
                    const rx = Number(parts[0])
                    const tx = Number(parts[8])
                    if (root.activeIface === iface && root.lastRx >= 0 && rx >= root.lastRx && tx >= root.lastTx) {
                        root.downRate = root.formatBytes((rx - root.lastRx) / 3.0)
                        root.upRate = root.formatBytes((tx - root.lastTx) / 3.0)
                    }
                    root.activeIface = iface
                    root.lastRx = rx
                    root.lastTx = tx
                    return
                }
            }
        }
        Component.onCompleted: running = true
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        onTriggered: {
            if (!netDevProc.running)
                netDevProc.running = true
        }
    }

    onClicked: button => {
        if (button === Qt.LeftButton)
            Quickshell.execDetached(["nm-connection-editor"])
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.iconText
        color: root.isConnected ? Theme.blu : Theme.white
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
