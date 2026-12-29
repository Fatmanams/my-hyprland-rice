pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Services.SystemTray
import Quickshell.Widgets
import ".."

Item {
    id: root

    property var parentWindow: null
    readonly property var trayItems: SystemTray.items.values

    visible: trayItems.length > 0
    implicitWidth: visible ? trayRow.implicitWidth + Theme.modulePadding * 2 : 0
    implicitHeight: Theme.barHeight

    Row {
        id: trayRow
        anchors.centerIn: parent
        spacing: 12

        Repeater {
            model: root.trayItems

            delegate: Item {
                id: trayItemRoot
                required property var modelData

                width: 16
                height: Theme.barHeight

                IconImage {
                    anchors.centerIn: parent
                    implicitSize: 12
                    source: trayItemRoot.modelData.icon
                }

                QsMenuAnchor {
                    id: itemMenu
                    anchor.item: trayItemRoot
                    anchor.edges: Edges.Bottom
                    menu: trayItemRoot.modelData.hasMenu ? trayItemRoot.modelData.menu : null
                }

                MouseArea {
                    id: trayMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                    cursorShape: Qt.PointingHandCursor

                    onClicked: mouse => {
                        const item = trayItemRoot.modelData
                        if (mouse.button === Qt.LeftButton) {
                            if (item.onlyMenu && item.hasMenu)
                                itemMenu.open()
                            else
                                item.activate()
                        } else if (mouse.button === Qt.RightButton) {
                            if (item.hasMenu)
                                itemMenu.open()
                        } else if (mouse.button === Qt.MiddleButton) {
                            item.secondaryActivate()
                        }
                    }
                }

                PopupWindow {
                    visible: trayMouse.containsMouse && (trayItemRoot.modelData.tooltipTitle !== "" || trayItemRoot.modelData.title !== "") && root.parentWindow !== null
                    color: "transparent"
                    anchor.item: trayItemRoot
                    anchor.edges: Edges.Bottom

                    implicitWidth: trayTipFrame.implicitWidth
                    implicitHeight: trayTipFrame.implicitHeight

                    Rectangle {
                        id: trayTipFrame
                        implicitWidth: trayTipText.implicitWidth + 16
                        implicitHeight: trayTipText.implicitHeight + 10
                        color: Theme.bg
                        border.width: 1
                        border.color: Theme.brblk

                        Text {
                            id: trayTipText
                            anchors.centerIn: parent
                            text: trayItemRoot.modelData.tooltipTitle !== "" ? trayItemRoot.modelData.tooltipTitle : trayItemRoot.modelData.title
                            color: Theme.fg
                            font.family: Theme.fontFamily
                            font.pixelSize: Math.max(11, Theme.fontSize - 2)
                        }
                    }
                }
            }
        }
    }
}
