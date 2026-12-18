import QtQuick
import Quickshell.Hyprland

Text {
    text: Hyprland.focusedWorkspace?.name ?? ""
    color: Theme.text
    font.family: Theme.fontFamily
    font.pixelSize: Theme.fontSize
}
