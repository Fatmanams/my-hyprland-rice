import QtQuick
import Quickshell
import Quickshell.Io
import ".."

BarModule {
    id: root

    property int usagePercent: 0
    property real lastTotal: -1
    property real lastIdle: -1

    tooltipText: "CPU: " + usagePercent + "%\nClick to open btop"

    Process {
        id: cpuProc
        command: ["head", "-n", "1", "/proc/stat"]
        stdout: StdioCollector {
            onStreamFinished: {
                const parts = text.trim().split(/\s+/)
                if (parts.length < 5 || parts[0] !== "cpu")
                    return
                let total = 0
                for (let i = 1; i < parts.length; i++)
                    total += Number(parts[i]) || 0
                const idle = (Number(parts[4]) || 0) + (Number(parts[5]) || 0)
                if (root.lastTotal >= 0 && total > root.lastTotal) {
                    const dTotal = total - root.lastTotal
                    const dIdle = idle - root.lastIdle
                    root.usagePercent = Math.max(0, Math.min(100, Math.round((1 - dIdle / dTotal) * 100)))
                }
                root.lastTotal = total
                root.lastIdle = idle
            }
        }
        Component.onCompleted: running = true
    }

    Timer {
        interval: 300
        running: true
        repeat: false
        onTriggered: {
            if (!cpuProc.running)
                cpuProc.running = true
        }
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: {
            if (!cpuProc.running)
                cpuProc.running = true
        }
    }

    onClicked: button => {
        if (button === Qt.LeftButton)
            Quickshell.execDetached(["ghostty", "-e", "btop"])
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "\udb80\udf5b " + root.usagePercent + "%"
        color: Theme.grn
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
