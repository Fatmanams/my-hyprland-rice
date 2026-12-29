import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Layouts

PanelWindow {
    id: root

    property bool opened: false

    property string hostName: "host"
    property string clockTime: ""
    property string cpu: "--"
    property string ram: "--"
    property string gpu: "--"
    property string uptime: "--"

    property real slide: 0

    visible: opened || anim.running

    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "quickshell-dashboard"

    implicitWidth: 420
    implicitHeight: 290

    anchors {
        top: true
    }

    margins {
        top: Theme.marginTop + Theme.barHeight + Theme.marginBottom
    }

    color: "transparent"

    function updateClock() {
        root.clockTime = Qt.formatDateTime(new Date(), "HH:mm")
    }

    NumberAnimation {
        id: anim
        target: root
        property: "slide"
        to: root.opened ? 1 : 0
        duration: 180
        easing.type: Easing.OutCubic
    }

    onOpenedChanged: {
        anim.to = opened ? 1 : 0
        anim.restart()

        if (opened) {
            root.updateClock()
            if (!stats.running)
                stats.running = true
        }
    }

    Process {
        id: hostnameProc
        command: ["uname", "-n"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = text.trim()
                if (value !== "")
                    root.hostName = value
            }
        }
        Component.onCompleted: running = true
    }

    Process {
        id: stats

        command: [
            "sh", "-c",
            "export LC_ALL=C; " +
            "cpu=$(top -bn1 | awk '/Cpu\\(s\\)/ {for(i=1;i<=NF;i++) if($i ~ /^id,?$/) {printf \"%.0f%%\",100-$(i-1); exit}}'); " +
            "ram=$(free -h | awk '/^Mem:/ {print $3 \" / \" $2}'); " +
            "gpu=; " +
            "for f in /sys/class/drm/card*/device/gpu_busy_percent; do " +
            "case \"$f\" in *-*) continue;; esac; " +
            "if [ -r \"$f\" ]; then gpu=$(cat \"$f\"); break; fi; done; " +
            "up=$(awk '{s=int($1); printf \"%dd %02dh %02dm\",s/86400,(s%86400)/3600,(s%3600)/60}' /proc/uptime); " +
            "if [ -n \"$gpu\" ]; then gpu=\"${gpu}%\"; else gpu=\"N/A\"; fi; " +
            "printf '%s\\n%s\\n%s\\n%s\\n' \"${cpu:---}\" \"${ram:---}\" \"$gpu\" \"$up\""
        ]

        stdout: StdioCollector {
            onStreamFinished: {
                const values = text.trim().split("\n")

                if (values.length >= 4) {
                    root.cpu = values[0]
                    root.ram = values[1]
                    root.gpu = values[2]
                    root.uptime = values[3]
                }
            }
        }
    }

    Timer {
        interval: 3000
        running: root.opened
        repeat: true

        onTriggered: {
            root.updateClock()
            if (!stats.running)
                stats.running = true
        }
    }

    Component.onCompleted: {
        root.updateClock()
        stats.running = true
    }

    Rectangle {
        anchors.fill: parent
        color: Theme.bg
        border.width: 1
        border.color: Theme.brblk

        opacity: root.slide
        y: -12 * (1 - root.slide)

        Rectangle {
            anchors.fill: parent
            anchors.margins: 2
            color: "transparent"
            border.width: 1
            border.color: Theme.blk
        }

        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 10

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: root.hostName
                    color: Theme.cyn
                    font.family: Theme.fontFamily
                    font.pixelSize: 17
                    font.bold: Theme.fontBold
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: root.clockTime
                    color: Theme.fg
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                }
            }

            Rectangle {
                Layout.fillWidth: true
                Layout.preferredHeight: 1
                color: Theme.blk
            }

            GridLayout {
                Layout.fillWidth: true
                columns: 2
                columnSpacing: 6
                rowSpacing: 6

                Repeater {
                    model: [
                        { name: "cpu \uf4bc", value: root.cpu, accent: Theme.grn },
                        { name: "memory \uefc5", value: root.ram, accent: Theme.mag },
                        { name: "gpu \udb82\udcae", value: root.gpu, accent: Theme.blu },
                        { name: "uptime \uf4e3", value: root.uptime, accent: Theme.cyn }
                    ]

                    delegate: Rectangle {
                        id: card
                        required property var modelData

                        Layout.fillWidth: true
                        Layout.preferredHeight: 88

                        color: Theme.surface
                        border.width: 1
                        border.color: Theme.blk

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 10
                            spacing: 8

                            Text {
                                text: card.modelData.name
                                color: card.modelData.accent
                                font.family: Theme.fontFamily
                                font.pixelSize: 11
                                font.bold: Theme.fontBold
                            }

                            Text {
                                text: card.modelData.value
                                color: Theme.white
                                font.family: Theme.fontFamily
                                font.pixelSize: 17
                                font.bold: Theme.fontBold
                                elide: Text.ElideRight

                                Layout.fillWidth: true
                            }
                        }
                    }
                }
            }

            Item {
                Layout.fillHeight: true
            }

            RowLayout {
                Layout.fillWidth: true

                Text {
                    text: "quickshell"
                    color: Theme.fg
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }

                Item { Layout.fillWidth: true }

                Text {
                    text: "Fedora"
                    color: Theme.brblk
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                }
            }
        }
    }
}
