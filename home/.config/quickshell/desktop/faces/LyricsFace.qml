// ╭──────────────────────────────────────────────────────────────────────────╮
// │                                                                          │
// │   L Y R I C S   F A C E                                                  │
// │   the lyrics of what is playing, and nothing else                        │
// │                                                                          │
// │   github.com/andreumassanet/impasto                                      │
// │                                                                          │
// ╰──────────────────────────────────────────────────────────────────────────╯

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Effects

import "../../theme"
import "../../services"

// Only the words, the same in every theme: the player is its own widget. In
// every family the lines running past, with the sung one held in the middle
// and the ones around it fading; the type follows the room. With no line to
// show, the reason, where the lines would be.
Item {
    id: root

    property string family: "4x2"
    property var ink: DesktopService.inkFor(null)
    property var row: null

    // "left", "center" or "right"; untouched means centred.
    readonly property string align: root.row && (root.row.align === "left" || root.row.align === "right")
        ? root.row.align : "center"
    readonly property int textAlign: root.align === "left" ? Text.AlignLeft
        : root.align === "right" ? Text.AlignRight : Text.AlignHCenter

    readonly property int padding: root.width > 300 ? 22 : 18
    readonly property int size: root.family === "2x2" ? 16
        : (root.family === "8x2" || root.family === "7x2") ? 22
        : (root.family === "4x4" || root.family === "5x4") ? 21 : 19

    Component.onCompleted: LyricsService.subscribe()
    Component.onDestruction: LyricsService.release()

    // One lyric row, height and gap: the header and footer are one row, so
    // the first line starts at the second row and the last one ends at the
    // second-last, mirroring each other, before the active line is allowed
    // into the middle.
    Text {
        id: probe
        visible: false
        text: "Ag"
        font.family: "SF Pro Text"
        font.pixelSize: root.size
        font.weight: Font.Bold
    }
    readonly property real rowStep: Math.ceil(probe.implicitHeight) + Math.round(root.size / 2)

    // Keeps the active line in the middle once it gets there: the first
    // lines start one row down and walk to the middle, the last stop one row
    // short of the bottom, and the track glides between.
    function follow(animate = true): void {
        const index = LyricsService.synced ? LyricsService.current : -1
        const height = lines.height
        let target = LyricsService.synced ? root.rowStep : root.padding
        if (index >= 0) {
            const item = lineRepeater.itemAt(index)
            if (item) {
                target = height / 2 - (item.y + item.height / 2)
                target = Math.max(height - column.height - root.rowStep,
                    Math.min(root.rowStep, target))
            }
        }
        slide.stop()
        if (!animate) {
            track.y = target
            return
        }
        slide.from = track.y
        slide.to = target
        slide.start()
    }

    NumberAnimation {
        id: slide
        target: track
        property: "y"
        duration: Theme.durationMorph
        easing.type: Theme.easing
    }

    Connections {
        target: LyricsService
        function onCurrentChanged(): void { root.follow() }
        function onSyncedChanged(): void { root.follow(false) }
    }

    // ── THE LINES ───────────────────────────────────────────────────────────

    Item {
        id: lines

        anchors.fill: parent
        anchors.leftMargin: root.padding
        anchors.rightMargin: root.padding
        anchors.topMargin: 8
        anchors.bottomMargin: 8
        visible: LyricsService.available && !LyricsService.instrumental
        clip: true

        onHeightChanged: root.follow(false)

        layer.enabled: true
        layer.effect: MultiEffect {
            maskEnabled: true
            maskSource: fade
            maskThresholdMin: 0.5
            maskSpreadAtMin: 1
        }

        Item {
            id: track

            width: lines.width
            height: column.height
            y: LyricsService.synced ? root.rowStep : root.padding

            Column {
                id: column

                width: parent.width
                spacing: Math.round(root.size / 2)
                onHeightChanged: root.follow(false)

                Repeater {
                    id: lineRepeater

                    model: LyricsService.lines
                    onCountChanged: root.follow(false)

                    delegate: Text {
                        id: verse

                        required property var modelData
                        required property int index

                        readonly property int away: LyricsService.current < 0
                            ? (LyricsService.synced ? verse.index + 1 : 1)
                            : Math.abs(verse.index - LyricsService.current)

                        width: lines.width
                        text: verse.modelData.text !== "" ? verse.modelData.text : "♪"
                        wrapMode: Text.Wrap
                        horizontalAlignment: root.textAlign
                        font.family: "SF Pro Text"
                        font.pixelSize: root.size
                        font.weight: Font.Bold
                        color: "#ffffff"
                        opacity: verse.away === 0 ? 1 : Math.max(0.2, 0.45 - 0.1 * (verse.away - 1))

                        Behavior on opacity {
                            NumberAnimation { duration: Theme.durationMorph; easing.type: Theme.easing }
                        }
                    }
                }
            }
        }
    }

    Rectangle {
        id: fade

        anchors.fill: lines
        visible: false
        layer.enabled: true
        gradient: Gradient {
            GradientStop { position: 0.0; color: "transparent" }
            GradientStop { position: 0.2; color: "white" }
            GradientStop { position: 0.8; color: "white" }
            GradientStop { position: 1.0; color: "transparent" }
        }
    }
}
