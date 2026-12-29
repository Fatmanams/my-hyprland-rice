import QtQuick
import Quickshell.Io
import ".."

BarModule {
    id: root
    property string taskText: "NTA"

    tooltipText: root.taskText
    interactive: false
    showHoverUnderline: false

    Process {
        id: taskProc
        command: [
            "sh", "-c",
            "if [ -x \"$HOME/.config/waybar/omarchy-scripts/task-list.sh\" ]; then " +
            "  \"$HOME/.config/waybar/omarchy-scripts/task-list.sh\"; " +
            "elif command -v task >/dev/null 2>&1; then " +
            "  desc=$(task +ACTIVE export 2>/dev/null | jq -er '.[0].description' 2>/dev/null || true); " +
            "  printf '%s\\n' \"${desc:-NTA}\"; " +
            "else " +
            "  printf 'NTA\\n'; " +
            "fi"
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                root.taskText = value !== "" ? value : "NTA"
            }
        }

        Component.onCompleted: running = true
    }

    Timer {
        interval: 5000
        running: true
        repeat: true
        onTriggered: {
            if (!taskProc.running)
                taskProc.running = true
        }
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: "\uf0ae  " + root.taskText
        color: Theme.white
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
        elide: Text.ElideRight
        maximumLineCount: 1
    }
}
