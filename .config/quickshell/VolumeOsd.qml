import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

Scope {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink

    PwObjectTracker {
        objects: [root.sink]
    }

    property bool armed: false
    Timer {
        interval: 1000
        running: true
        onTriggered: root.armed = true
    }

    Connections {
        target: root.sink?.audio ?? null
        function onVolumeChanged() { root.show() }
        function onMutedChanged() { root.show() }
    }

    function show() {
        if (!armed)
            return;
        osd.visible = true;
        hideTimer.restart();    // each change resets the countdown
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: osd.visible = false
    }

    PanelWindow {
        id: osd
        visible: false

        // Anchored only to the bottom, so it's centered horizontally
        anchors.bottom: true
        margins.bottom: 60
        exclusionMode: ExclusionMode.Ignore

        implicitWidth: 300
        implicitHeight: 50
        color: "transparent"

        Rectangle {
            anchors.fill: parent
            radius: 8
            color: Theme.base
            border.width: 1
            border.color: Theme.highlightMed

            readonly property real volume: root.sink?.audio?.volume ?? 0
            readonly property bool muted: root.sink?.audio?.muted ?? false

            // Speaker icon (Nerd Font): crossed out when muted
            Text {
                id: icon
                anchors.left: parent.left
                anchors.leftMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                text: parent.muted ? String.fromCodePoint(0xF075F) : String.fromCodePoint(0xF057E)
                color: parent.muted ? Theme.muted : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize + 4
            }

            // Percentage, fixed width so the bar doesn't shift as digits change
            Text {
                id: percent
                anchors.right: parent.right
                anchors.rightMargin: 14
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                horizontalAlignment: Text.AlignRight
                text: Math.round(parent.volume * 100) + "%"
                color: parent.muted ? Theme.muted : Theme.text
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
            }

            // Bar: a dim track with a filled part whose width follows the volume
            Rectangle {
                id: track
                anchors.left: icon.right
                anchors.right: percent.left
                anchors.leftMargin: 12
                anchors.rightMargin: 12
                anchors.verticalCenter: parent.verticalCenter
                height: 6
                radius: 3
                color: Theme.highlightMed

                Rectangle {
                    width: parent.width * Math.min(parent.parent.volume, 1)
                    height: parent.height
                    radius: parent.radius
                    color: parent.parent.muted ? Theme.muted : Theme.iris
                }
            }
        }
    }
}
