import Quickshell
import QtQuick

Scope {
    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property var modelData
            screen: modelData

            anchors {
                top: true
                left: true
                right: true
            }

            exclusionMode: ExclusionMode.Normal
            exclusiveZone: 0

            implicitHeight: hoverArea.containsMouse ? 25 : 3
            color: "transparent"

            MouseArea {
                id: hoverArea
                anchors.fill: parent
                hoverEnabled: true
            }

            Rectangle {
                visible: hoverArea.containsMouse  // hides the bar and every widget inside it
                anchors.fill: parent
                color: Theme.base

                WorkspaceWidget {
                    anchors.left: parent.left
                    anchors.leftMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                }

                ClockWidget {
                    anchors.right: parent.right
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                }
            }
        }
    }
}
