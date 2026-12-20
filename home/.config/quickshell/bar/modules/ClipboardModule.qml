// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C L I P B O A R D   M O D U L E                                        │
// │   clipboard · recent copies when open                                    │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

import QtQuick
import QtQuick.Layouts
import Quickshell

import "../../theme"
import "../../services"
import "../../components"

// The latest copies, one line each, and a button that opens the deck; a row
// copies its entry again. The full history lives in the panel.
Item {
    id: root

    implicitWidth: holder.implicitWidth
    implicitHeight: holder.implicitHeight

    readonly property int count: ClipboardService.count

    Loader {
        id: holder
        anchors.fill: parent
        sourceComponent: detail
    }

    function openDeck(): void {
        ModuleService.requestPanel("clipboard")
    }

    Component {
        id: detail

        ModuleCard {
            title: Tr.t("Clipboard")
            subtitle: root.count === 0
                ? Tr.t("Nothing copied yet")
                : Tr.t(root.count === 1 ? "%1 copy" : "%1 copies").arg(root.count)

            mark: RingIndicator {
                anchors.fill: parent
                thickness: 3
                progress: 0
                trackColor: Theme.indicatorDim

                Text {
                    anchors.centerIn: parent
                    text: "󰅍"
                    font.family: Theme.fontMono
                    font.pixelSize: 20
                    color: Theme.indicator
                }
            }

            // The last three, most recent first.
            Repeater {
                model: ScriptModel {
                    values: ClipboardService.entries.slice(0, 3)
                    objectProp: "key"
                }

                Item {
                    id: row

                    required property var modelData

                    Layout.fillWidth: true
                    Layout.preferredHeight: Theme.cardRow

                    // The hover reaches past the row, so its text lines up
                    // with the card's other rows.
                    Rectangle {
                        anchors.fill: parent
                        anchors.leftMargin: -8
                        anchors.rightMargin: -8
                        radius: Theme.radiusSmall
                        color: Theme.surfaceHoverIn(QsWindow.window)
                        opacity: rowMouse.containsMouse ? 1 : 0

                        Behavior on opacity { NumberAnimation { duration: Theme.durationFast } }
                    }

                    RowLayout {
                        anchors.fill: parent
                        spacing: 10

                        Rectangle {
                            Layout.preferredWidth: 8
                            Layout.preferredHeight: 8
                            radius: 4
                            color: row.modelData.kind === "image" ? Theme.accent : Theme.textMuted
                        }

                        Text {
                            Layout.fillWidth: true
                            text: ClipboardService.title(row.modelData)
                            elide: Text.ElideRight
                            font.family: Theme.fontFamily
                            font.pixelSize: Theme.fontSizeSmall
                            color: ClipboardService.title(row.modelData) === ""
                                ? Theme.textMuted : Theme.text
                        }

                        Text {
                            text: ClipboardService.since(row.modelData.copied)
                            font.family: Theme.fontMono
                            font.pixelSize: Theme.fontSizeSmall
                            color: Theme.textMuted
                        }
                    }

                    MouseArea {
                        id: rowMouse
                        anchors.fill: parent
                        hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor
                        onClicked: ClipboardService.copy(row.modelData.key)
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                Layout.preferredHeight: Theme.cardRow
                spacing: 8

                Item { Layout.fillWidth: true }

                PillButton {
                    implicitHeight: Theme.cardRow
                    visible: root.count > 0
                    text: Tr.t("Clear")
                    icon: "󰆴"
                    onClicked: ClipboardService.wipe()
                }

                PillButton {
                    implicitHeight: Theme.cardRow
                    text: Tr.t("Open")
                    icon: "󰏫"
                    onClicked: root.openDeck()
                }
            }
        }
    }
}
