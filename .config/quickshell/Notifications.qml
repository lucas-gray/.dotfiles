import Quickshell
import Quickshell.Services.Notifications
import QtQuick

Scope {
    NotificationServer {
        id: server
        onNotification: notif => notif.tracked = true
    }

    PanelWindow {
        visible: popups.count > 0

        anchors {
            top: true
            right: true
        }
        margins {
            top: 10
            right: 10
        }
        exclusionMode: ExclusionMode.Ignore

        implicitWidth: 350
        implicitHeight: column.implicitHeight
        color: "transparent"

        Column {
            id: column
            width: parent.width
            spacing: 8

            Repeater {
                id: popups
                model: server.trackedNotifications

                // One card per notification
                delegate: Rectangle {
                    id: card
                    required property Notification modelData

                    width: column.width
                    implicitHeight: content.implicitHeight + 20
                    radius: 8
                    color: Theme.base
                    border.width: 1
                    border.color: modelData.urgency === NotificationUrgency.Critical ? Theme.love : Theme.highlightMed

                    Column {
                        id: content
                        anchors {
                            top: parent.top
                            left: parent.left
                            right: parent.right
                            margins: 10
                        }
                        spacing: 4

                        Text {
                            width: parent.width
                            text: card.modelData.summary
                            color: Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                            font.bold: true
                            elide: Text.ElideRight
                        }

                        Text {
                            width: parent.width
                            visible: text !== ""
                            text: card.modelData.body
                            color: Theme.subtle
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize - 2
                            wrapMode: Text.Wrap
                            maximumLineCount: 4
                            elide: Text.ElideRight
                        }
                    }

                    // Auto-hide after the app's requested time, or 5 seconds by default.
                    // Critical notifications stay until clicked.
                    Timer {
                        running: card.modelData.urgency !== NotificationUrgency.Critical
                        interval: (card.modelData.expireTimeout > 0 ? card.modelData.expireTimeout : 5) * 1000
                        onTriggered: card.modelData.expire()
                    }

                    // Click to dismiss
                    MouseArea {
                        anchors.fill: parent
                        onClicked: card.modelData.dismiss()
                    }
                }
            }
        }
    }
}
