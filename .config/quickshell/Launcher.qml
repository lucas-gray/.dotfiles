import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import QtQuick.Controls

Scope {
    id: root

    // Run an app and close the launcher
    function launch(entry) {
        if (!entry)
            return;
        entry.execute();
        launcher.visible = false;
    }

    IpcHandler {
        target: "launcher"
        function toggle(): void {
            launcher.visible = !launcher.visible;
        }
    }

    PanelWindow {
        id: launcher
        visible: false

        implicitWidth: 500
        implicitHeight: 400
        color: "transparent"

        WlrLayershell.layer: WlrLayer.Overlay                  // above everything, including the bar
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive // take all keyboard input while open
        exclusionMode: ExclusionMode.Ignore                    // don't reserve space or get pushed by the bar

        // Start fresh every time the launcher opens
        onVisibleChanged: {
            if (visible) {
                search.text = "";
                list.currentIndex = 0;
                search.forceActiveFocus();
            }
        }

        Rectangle {
            anchors.fill: parent
            color: Theme.base
            radius: 8

            TextField {
                id: search
                anchors {
                    top: parent.top
                    left: parent.left
                    right: parent.right
                    margins: 10
                }
                focus: true

                color: Theme.text
                placeholderTextColor: Theme.muted
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSize
                background: Rectangle {
                    color: Theme.surface
                    radius: 6
                }

                // New search text: go back to the top result
                onTextChanged: list.currentIndex = 0

                // Enter (main or keypad) launches the selected app
                onAccepted: root.launch(list.model[list.currentIndex])

                Keys.onEscapePressed: launcher.visible = false

                // Ctrl key bindings. Keys.onPressed runs before the TextField's
                // own handling, so accepting an event overrides Qt's default.
                Keys.onPressed: event => {
                    if (!(event.modifiers & Qt.ControlModifier))
                        return;
                    const pos = cursorPosition;
                    switch (event.key) {
                    // Results list (vim style)
                    case Qt.Key_J: list.incrementCurrentIndex(); break;
                    case Qt.Key_K: list.decrementCurrentIndex(); break;

                    // Text editing (emacs style)
                    case Qt.Key_B: cursorPosition = Math.max(0, pos - 1); break;      // back one char
                    case Qt.Key_F: cursorPosition = Math.min(length, pos + 1); break; // forward one char
                    case Qt.Key_A: cursorPosition = 0; break;                         // start of line
                    case Qt.Key_E: cursorPosition = length; break;                    // end of line
                    case Qt.Key_D: remove(pos, pos + 1); break;                       // delete char forward
                    case Qt.Key_H: if (pos > 0) remove(pos - 1, pos); break;          // delete char back
                    case Qt.Key_U: remove(0, pos); break;                             // delete to start
                    case Qt.Key_W:                                                    // delete word back
                        remove(pos - text.slice(0, pos).match(/\S*\s*$/)[0].length, pos);
                        break;
                    default: return; // anything else: let the TextField handle it
                    }
                    event.accepted = true;
                }
            }

            ListView {
                id: list
                anchors {
                    top: search.bottom
                    left: parent.left
                    right: parent.right
                    bottom: parent.bottom
                    margins: 10
                }
                clip: true      // don't draw rows outside the list while scrolling
                spacing: 2

                // All apps whose name contains the search text, sorted A-Z.
                // A binding: it re-runs whenever search.text changes.
                model: DesktopEntries.applications.values
                    .filter(app => app.name.toLowerCase().includes(search.text.toLowerCase()))
                    .sort((a, b) => a.name.localeCompare(b.name))

                // One row, created for each app in the model
                delegate: Rectangle {
                    id: row
                    required property var modelData   // the app (a DesktopEntry)
                    required property int index       // its position in the list

                    width: ListView.view.width
                    height: 36
                    radius: 6
                    color: list.currentIndex === index ? Theme.overlay : "transparent"

                    Row {
                        anchors.left: parent.left
                        anchors.leftMargin: 10
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 10

                        Image {
                            width: 24
                            height: 24
                            sourceSize.width: 24     // load the icon at display size
                            sourceSize.height: 24
                            source: Quickshell.iconPath(row.modelData.icon, "application-x-executable")
                        }

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: row.modelData.name
                            color: list.currentIndex === row.index ? Theme.gold : Theme.text
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSize
                        }
                    }

                    // Mouse: hovering selects a row, clicking launches it
                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onEntered: list.currentIndex = row.index
                        onClicked: root.launch(row.modelData)
                    }
                }
            }
        }
    }
}
