import QtQuick
import Quickshell.Services.UPower
import ".."

BarModule {
    id: root

    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: bat !== null && bat.ready && bat.isPresent && bat.isLaptopBattery
    readonly property int capacity: hasBattery ? Math.round(bat.percentage * 100) : 0
    readonly property int batState: hasBattery ? bat.state : UPowerDeviceState.Unknown
    readonly property bool isCharging: batState === UPowerDeviceState.Charging
    readonly property bool isPlugged: batState === UPowerDeviceState.PendingCharge
    readonly property bool isFull: batState === UPowerDeviceState.FullyCharged
    readonly property bool isWarning: !isCharging && !isPlugged && !isFull && capacity <= 20 && capacity > 10
    readonly property bool isCritical: !isCharging && !isPlugged && !isFull && capacity <= 10
    readonly property int powerWatts: hasBattery ? Math.round(Math.abs(bat.changeRate)) : 0

    readonly property var chargingIcons: [
        "\udb82\udc9c", "\udb80\udc86", "\udb80\udc87", "\udb80\udc88", "\udb82\udc9d",
        "\udb80\udc89", "\udb82\udc9e", "\udb80\udc8a", "\udb80\udc8b", "\udb80\udc85"
    ]
    readonly property var defaultIcons: [
        "\udb80\udc7a", "\udb80\udc7b", "\udb80\udc7c", "\udb80\udc7d", "\udb80\udc7e",
        "\udb80\udc7f", "\udb80\udc80", "\udb80\udc81", "\udb80\udc82", "\udb80\udc79"
    ]

    property bool blinkPhase: false

    visible: hasBattery
    interactive: false
    showHoverUnderline: false

    tooltipText: {
        if (isCharging)
            return powerWatts + "W\u2191 " + capacity + "%"
        if (batState === UPowerDeviceState.Discharging)
            return powerWatts + "W\u2193 " + capacity + "%"
        return capacity + "%"
    }

    Timer {
        interval: 500
        running: root.isCritical && root.visible
        repeat: true
        onTriggered: root.blinkPhase = !root.blinkPhase
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: {
            if (root.isFull)
                return "\udb80\udc85"
            if (root.isPlugged)
                return "\uf1e6"
            const idx = Math.max(0, Math.min(9, Math.floor(root.capacity / 10)))
            const icon = root.isCharging ? root.chargingIcons[idx] : root.defaultIcons[idx]
            return icon + " " + root.capacity + "%"
        }
        color: {
            if (root.isCritical)
                return root.blinkPhase ? Theme.white : "#ff0000"
            if (root.isWarning)
                return "#cc0000"
            return Theme.mag
        }
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
