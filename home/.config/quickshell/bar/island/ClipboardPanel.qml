// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   C L I P B O A R D   P A N E L                                          │
// │   clipboard · the deck of everything copied                              │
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

// The clipboard history as a deck, newest first: the same grid of cards as
// the notes, on plain ground with the interface font. Arrows walk the deck
// and ring the card they land on, Ctrl+C copies it back to the clipboard and
// closes, Delete forgets it. A press copies the card too.
FocusScope {
    id: root

    signal closed()

    // Three cards across, at the notes' size. Laid out at the declared size
    // from the first frame, whatever size the island is animating through.
    readonly property int cardWidth: 160
    readonly property int cardHeight: 120
    readonly property int gap: 12
    readonly property int roomWidth: ClipboardService.panelWidth - 2 * Theme.panelPadding
    readonly property int roomHeight: ClipboardService.panelHeight - 2 * Theme.panelPadding

    Component.onCompleted: root.forceActiveFocus()

    // Escape is left unhandled, so it bubbles to the island and closes.

    ColumnLayout {
        id: page

        width: root.roomWidth
        height: root.roomHeight
        spacing: 12

        Component.onCompleted: {
            grid.currentIndex = 0
            grid.forceActiveFocus()
        }

        function copyCurrent(): void {
            const entry = ClipboardService.entries[grid.currentIndex]
            if (!entry)
                return
            root.copyEntry(entry)
        }

        function forgetCurrent(): void {
            const entry = ClipboardService.entries[grid.currentIndex]
            if (!entry)
                return
            ClipboardService.forget(entry.key)
        }

        Item {
            Layout.fillWidth: true
            Layout.fillHeight: true

            GridView {
                id: grid

                anchors.fill: parent
                clip: true
                model: ScriptModel {
                    values: ClipboardService.entries
                    objectProp: "key"
                }
                cellWidth: root.cardWidth + root.gap
                cellHeight: root.cardHeight + root.gap
                boundsBehavior: Flickable.StopAtBounds
                currentIndex: 0

                readonly property bool walking: grid.activeFocus

                Keys.onPressed: event => {
                    switch (event.key) {
                    case Qt.Key_Left:
                        grid.moveCurrentIndexLeft()
                        event.accepted = true
                        break
                    case Qt.Key_Right:
                        grid.moveCurrentIndexRight()
                        event.accepted = true
                        break
                    case Qt.Key_Up:
                        grid.moveCurrentIndexUp()
                        event.accepted = true
                        break
                    case Qt.Key_Down:
                        grid.moveCurrentIndexDown()
                        event.accepted = true
                        break
                    case Qt.Key_Return:
                    case Qt.Key_Enter:
                    case Qt.Key_Space:
                        page.copyCurrent()
                        event.accepted = true
                        break
                    case Qt.Key_Delete:
                        page.forgetCurrent()
                        event.accepted = true
                        break
                    case Qt.Key_C:
                        if (event.modifiers & Qt.ControlModifier) {
                            page.copyCurrent()
                            event.accepted = true
                        }
                        break
                    }
                }

                delegate: Item {
                    id: slot

                    required property var modelData
                    required property int index

                    readonly property var entry: slot.modelData
                    readonly property bool current: grid.walking && grid.currentIndex === slot.index

                    width: grid.cellWidth
                    height: grid.cellHeight

                    // Plain card: no paper, no handwriting — the interface
                    // font on the island's own ground.
                    Rectangle {
                        id: card

                        width: root.cardWidth
                        height: root.cardHeight
                        radius: Theme.paperRadius
                        color: slot.current || cardMouse.containsMouse
                            ? Theme.surfaceHoverIn(QsWindow.window) : Theme.surfaceIn(QsWindow.window)
                        border.color: slot.current ? Theme.accent : Theme.borderIn(QsWindow.window)
                        border.width: slot.current ? 2 : 1

                        Behavior on color { ColorAnimation { duration: Theme.durationFast } }
                        Behavior on border.color { ColorAnimation { duration: Theme.durationFast } }

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 6

                            RowLayout {
                                Layout.fillWidth: true
                                spacing: 6

                                Text {
                                    Layout.fillWidth: true
                                    text: (slot.entry.kind === "image" ? "󰋩" : "󰅍")
                                        + "  " + ClipboardService.weigh(slot.entry.bytes)
                                    elide: Text.ElideRight
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeLabel
                                    color: Theme.textMuted
                                }

                                Text {
                                    text: ClipboardService.since(slot.entry.copied)
                                    font.family: Theme.fontMono
                                    font.pixelSize: Theme.fontSizeLabel
                                    color: Theme.textMuted
                                }
                            }

                            Text {
                                visible: slot.entry.kind !== "image"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                text: ClipboardService.title(slot.entry)
                                wrapMode: Text.Wrap
                                elide: Text.ElideRight
                                maximumLineCount: 5
                                verticalAlignment: Text.AlignTop
                                font.family: Theme.fontFamily
                                font.pixelSize: Theme.fontSizeRegular
                                color: Theme.text
                            }

                            Text {
                                visible: slot.entry.kind === "image"
                                Layout.fillWidth: true
                                Layout.fillHeight: true
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: "󰋩"
                                font.family: Theme.fontMono
                                font.pixelSize: 32
                                color: Theme.textMuted
                            }
                        }

                        MouseArea {
                            id: cardMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: root.copyEntry(slot.entry)
                        }
                    }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: ClipboardService.count === 0
                text: Tr.t("Copy something and it will show here")
                font.family: Theme.fontFamily
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }
        }

        // ── FOOTER ──────────────────────────────────────────────────────────

        RowLayout {
            Layout.fillWidth: true
            spacing: 12

            Text {
                text: {
                    const n = ClipboardService.count
                    if (n === 0)
                        return Tr.t("Nothing copied yet")
                    return Tr.t(n === 1 ? "%1 entry" : "%1 entries").arg(n)
                }
                elide: Text.ElideRight
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }

            Item { Layout.fillWidth: true }

            Text {
                visible: ClipboardService.count > 0
                text: Tr.t("Arrows move · Ctrl+C copy · Del forget")
                font.family: Theme.fontMono
                font.pixelSize: Theme.fontSizeSmall
                color: Theme.textMuted
            }

            PillButton {
                visible: ClipboardService.count > 0
                text: Tr.t("Clear")
                icon: "󰆴"
                onClicked: ClipboardService.wipe()
            }
        }
    }

    function copyEntry(entry: var): void {
        ClipboardService.copy(entry.key)
        root.closed()
    }

    // The deck may shrink under the ring: after forgetting or a wipe, keep it
    // on a card that still exists.
    Connections {
        target: ClipboardService

        function onEntriesChanged(): void {
            if (ClipboardService.count === 0)
                grid.currentIndex = 0
            else if (grid.currentIndex >= ClipboardService.count)
                grid.currentIndex = ClipboardService.count - 1
        }
    }
}
