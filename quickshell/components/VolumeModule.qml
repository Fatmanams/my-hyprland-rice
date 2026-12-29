import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import ".."

BarModule {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property bool isMuted: sink?.audio ? sink.audio.muted : false
    readonly property int volumePercent: sink?.audio ? Math.round(sink.audio.volume * 100) : 0
    readonly property bool isHeadset: {
        if (!sink)
            return false
        const iconName = String(sink.properties?.["device.icon-name"] ?? "").toLowerCase()
        const desc = String(sink.description ?? "").toLowerCase()
        return iconName.includes("headphone") || iconName.includes("headset") ||
            desc.includes("headphone") || desc.includes("headset")
    }

    readonly property string iconText: {
        if (isMuted)
            return "\ueee8"
        if (isHeadset)
            return "\uf025"
        if (volumePercent < 34)
            return "\uf026"
        if (volumePercent < 67)
            return "\uf027"
        return "\uf028"
    }

    tooltipText: isMuted ? "Muted" : ("Playing at " + volumePercent + "%")

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink]
    }

    onClicked: button => {
        if (button === Qt.LeftButton) {
            Quickshell.execDetached(["pavucontrol"])
        } else if (button === Qt.RightButton) {
            if (root.sink?.audio)
                root.sink.audio.muted = !root.sink.audio.muted
            else
                Quickshell.execDetached(["pamixer", "-t"])
        }
    }

    onWheelScrolled: angleDeltaY => {
        if (!root.sink?.audio || angleDeltaY === 0)
            return
        const step = angleDeltaY > 0 ? 0.02 : -0.02
        const next = Math.max(0.0, Math.min(1.5, root.sink.audio.volume + step))
        root.sink.audio.volume = next
    }

    Text {
        anchors.verticalCenter: parent.verticalCenter
        text: root.isMuted ? root.iconText : (root.iconText + " " + root.volumePercent + "%")
        color: root.isMuted ? Theme.red : Theme.mag
        font.family: Theme.fontFamily
        font.pixelSize: Theme.fontSize
        font.bold: Theme.fontBold
    }
}
