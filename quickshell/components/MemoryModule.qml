import QtQuick
import Quickshell.Io
import ".."

BarModule {
    id: root

    property string usedGiB: "0.00"
    property int usagePercent: 0

    interactive: false
    showHoverUnderline: false
    tooltipText: usagePercent + "%"

    Process {
        id: memProc
        command: ["head", "-n", "5", "/proc/meminfo"]
        stdout: StdioCollector {
            onStreamFinished: {
                let totalKb = 0
                let availKb = 0
                const lines = text.split("\n")
                for (let i = 0; i < lines.length; i++) {
                    const line = lines[i]
                    const totalMatch = line.match(/^MemTotal:\s+(\d+)/)
                    if (totalMatch)
                        totalKb = Number(totalMatch[1])
                    const availMatch = line.match(/^MemAvailable:\s+(\d+)/)
                    if (availMatch)
                        availKb = Number(availMatch[1])
                }
                if (totalKb > 0) {
                    const usedKb = Math.max(0, totalKb - availKb)
                    root.usedGiB = (usedKb / (1024 * 1024)).toFixed(2)
                    root.usagePercent = Math.round((usedKb / totalKb) * 100)
                }
            }
        }
        Component.onCompleted: running = true
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: {
            if (!memProc.running)
                memProc.running = true
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "\uf0c9 " + root.usedGiB + "GiB"
        color: Theme.mag
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
