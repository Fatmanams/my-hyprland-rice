import QtQuick
import Quickshell
import ".."

Item {
    id: root

    default property alias content: container.data
    property alias hovered: mouseArea.containsMouse

    property color backgroundColor: "transparent"
    property color hoverUnderlineColor: Theme.white
    property int horizontalPadding: Theme.modulePadding
    property int verticalPadding: 0
    property string tooltipText: ""
    property bool showHoverUnderline: true
    property var acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
    property var parentWindow: null
    property bool interactive: true

    signal clicked(int button)
    signal wheelScrolled(int angleDeltaY)

    implicitWidth: container.implicitWidth + horizontalPadding * 2
    implicitHeight: parent ? parent.height : Theme.barHeight

    Rectangle {
        anchors.fill: parent
        color: root.backgroundColor

        Rectangle {
            visible: root.showHoverUnderline && mouseArea.containsMouse
            anchors {
                left: parent.left
                right: parent.right
                bottom: parent.bottom
            }
            height: 3
            color: root.hoverUnderlineColor
        }
    }

    Item {
        id: container
        anchors {
            fill: parent
            leftMargin: root.horizontalPadding
            rightMargin: root.horizontalPadding
            topMargin: root.verticalPadding
            bottomMargin: root.verticalPadding
        }
        implicitWidth: childrenRect.width
        implicitHeight: childrenRect.height
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        enabled: root.interactive
        hoverEnabled: true
        acceptedButtons: root.acceptedButtons
        cursorShape: root.interactive ? Qt.PointingHandCursor : Qt.ArrowCursor

        onClicked: mouse => root.clicked(mouse.button)
        onWheel: wheel => root.wheelScrolled(wheel.angleDelta.y)
    }

    PopupWindow {
        id: tooltipPopup
        visible: root.tooltipText !== "" && mouseArea.containsMouse && root.parentWindow !== null
        color: "transparent"

        anchor.item: root
        anchor.edges: Edges.Bottom

        implicitWidth: tooltipFrame.implicitWidth
        implicitHeight: tooltipFrame.implicitHeight

        Rectangle {
            id: tooltipFrame
            implicitWidth: tooltipLabel.implicitWidth + 16
            implicitHeight: tooltipLabel.implicitHeight + 10
            color: Theme.bg
            border.width: 1
            border.color: Theme.brblk

            Text {
                id: tooltipLabel
                anchors.centerIn: parent
                text: root.tooltipText
                color: Theme.fg
                font.family: Theme.fontFamily
                font.pixelSize: Math.max(11, Theme.fontSize - 2)
                font.bold: false
            }
        }
    }
}
