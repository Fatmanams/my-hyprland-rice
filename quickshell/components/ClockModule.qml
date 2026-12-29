import QtQuick
import ".."

BarModule {
    id: root

    property bool showAltFormat: false
    property string displayText: ""

    signal toggleDashboard()

    tooltipText: "Left-click: Dashboard\nRight-click: Alternate date"

    function formatClock() {
        const now = new Date()
        if (root.showAltFormat) {
            root.displayText = "\udb80\udced " + Qt.formatDateTime(now, "dd MMMM yyyy")
            return
        }

        const hours12 = now.getHours() % 12 || 12
        const hh = String(hours12).padStart(2, "0")
        const mm = String(now.getMinutes()).padStart(2, "0")
        const dayName = Qt.formatDateTime(now, "ddd")
        const dayNum = Qt.formatDateTime(now, "dd")
        root.displayText = "\udb85\udc4d  " + hh + ":" + mm + " " + dayName + " \uf444  \udb80\udced " + dayNum + " "
    }

    Component.onCompleted: formatClock()

    onClicked: button => {
        if (button === Qt.LeftButton) {
            root.toggleDashboard()
        } else if (button === Qt.RightButton) {
            root.showAltFormat = !root.showAltFormat
            root.formatClock()
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.formatClock()
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.displayText
        color: Theme.cyn
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
