pragma Singleton
import QtQuick

QtObject {
    // Tokyo Night palette from waybar/style.css
    readonly property color bg: "#101119"
    readonly property color fg: "#a9b1d6"
    readonly property color blk: "#32344a"
    readonly property color red: "#f7768e"
    readonly property color grn: "#9ece6a"
    readonly property color ylw: "#e0af68"
    readonly property color blu: "#7aa2f7"
    readonly property color mag: "#ad8ee6"
    readonly property color cyn: "#0db9d7"
    readonly property color brblk: "#444b6a"
    readonly property color white: "#ffffff"
    readonly property color surface: "#161824"

    // Typography from waybar/style.css, falling back to an installed Nerd Font
    readonly property string fontFamily: {
        const installed = Qt.fontFamilies()
        if (installed.indexOf("Iosevka Nerd Font") !== -1)
            return "Iosevka Nerd Font"
        if (installed.indexOf("JetBrainsMono Nerd Font") !== -1)
            return "JetBrainsMono Nerd Font"
        return "monospace"
    }
    readonly property int fontSize: 14
    readonly property bool fontBold: true

    // Bar geometry from waybar/config.jsonc
    readonly property int barHeight: 32
    readonly property int marginTop: 3
    readonly property int marginLeft: 6
    readonly property int marginRight: 6
    readonly property int marginBottom: 3
    readonly property int modulePadding: 8
}
