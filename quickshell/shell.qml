pragma ComponentBehavior: Bound
import Quickshell
import Quickshell.Wayland
import QtQuick
import "components"

ShellRoot {
    id: root

    property bool dashboardOpen: false

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: bar

            required property var modelData
            screen: modelData

            WlrLayershell.layer: WlrLayer.Top
            WlrLayershell.namespace: "quickshell-bar"

            anchors {
                top: true
                left: true
                right: true
            }

            margins {
                top: Theme.marginTop
                left: Theme.marginLeft
                right: Theme.marginRight
                bottom: Theme.marginBottom
            }

            implicitHeight: Theme.barHeight
            exclusiveZone: Theme.barHeight + Theme.marginTop + Theme.marginBottom
            color: Theme.bg

            Item {
                anchors.fill: parent

                Row {
                    id: leftModules
                    anchors {
                        left: parent.left
                        top: parent.top
                        bottom: parent.bottom
                    }
                    spacing: 0

                    Workspaces {}

                    TaskIndicator {
                        parentWindow: bar
                    }

                    BarModule {
                        parentWindow: bar
                        tooltipText: "Launcher\nLeft: rofi \u00b7 Right: ghostty"
                        acceptedButtons: Qt.LeftButton | Qt.RightButton

                        onClicked: button => {
                            if (button === Qt.LeftButton)
                                Quickshell.execDetached(["rofi", "-show", "drun"])
                            else if (button === Qt.RightButton)
                                Quickshell.execDetached(["ghostty"])
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\udb80\udc3b"
                            color: Theme.grn
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize + 1
                            font.bold: Theme.fontBold
                        }
                    }
                }

                ClockModule {
                    id: centerClock
                    anchors {
                        horizontalCenter: parent.horizontalCenter
                        top: parent.top
                        bottom: parent.bottom
                    }
                    parentWindow: bar
                    onToggleDashboard: root.dashboardOpen = !root.dashboardOpen
                }

                Row {
                    id: rightModules
                    anchors {
                        right: parent.right
                        top: parent.top
                        bottom: parent.bottom
                    }
                    spacing: 0

                    NetworkModule {
                        parentWindow: bar
                    }

                    BluetoothModule {
                        parentWindow: bar
                    }

                    SystemTrayModule {
                        parentWindow: bar
                    }

                    CpuModule {
                        parentWindow: bar
                    }

                    MemoryModule {
                        parentWindow: bar
                    }

                    VolumeModule {
                        parentWindow: bar
                    }

                    BatteryModule {
                        parentWindow: bar
                    }
                }
            }
        }
    }

    Dashboard {
        id: dashboard
        opened: root.dashboardOpen
    }
}
