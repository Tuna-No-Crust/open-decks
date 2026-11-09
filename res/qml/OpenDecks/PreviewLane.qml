import ".." as Skin
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import QtQuick.Layouts
import "." as OD
import "camelot.js" as Camelot

// The Library's preview player ([PreviewDeck1], headphones only): a big
// scrolling waveform plus a tall overview of the track being previewed. The
// button at the left edge (thumb reach) starts / stops the preview of the
// highlighted track; holding A on the gamepad does the same while held. Tap
// or drag along the overview to jump through the track.
Item {
    id: root

    // [OpenDecks] preview is on (set by LibraryScreen).
    property bool previewing: false
    signal toggleRequested()

    readonly property string group: "[PreviewDeck1]"
    readonly property var player: Mixxx.PlayerManager.getPlayer(group)
    readonly property bool loaded: player?.isLoaded ?? false
    readonly property real analysing: player?.analyzerProgress ?? -1
    readonly property int hOverviewBig: 40 * OD.Tokens.scale
    readonly property int wButton: 104 * OD.Tokens.scale

    implicitHeight: OD.Tokens.s.s2 + OD.Tokens.layout.hWave + OD.Tokens.s.s1 + hOverviewBig + OD.Tokens.s.s2

    Mixxx.ControlProxy { id: bpm; group: root.group; key: "bpm" }
    Mixxx.ControlProxy { id: playposition; group: root.group; key: "playposition" }
    Mixxx.ControlProxy { id: duration; group: root.group; key: "duration" }

    function timeText(seconds) {
        const s = Math.max(0, Math.floor(seconds));
        return Math.floor(s / 60) + ":" + String(s % 60).padStart(2, "0");
    }

    RowLayout {
        anchors.fill: parent
        spacing: OD.Tokens.s.s2

        // ---- Preview button (outer edge = left thumb) -------------------
        Rectangle {
            id: button

            Layout.fillHeight: true
            Layout.preferredWidth: root.wButton
            border.color: root.previewing ? OD.Tokens.accent : OD.Tokens.line
            border.width: OD.Tokens.b1
            color: root.previewing ? OD.Tokens.selected : (tap.pressed ? OD.Tokens.raised : OD.Tokens.lane)
            Accessible.name: root.previewing ? "Stop the preview" : "Preview the highlighted track"
            Accessible.role: Accessible.Button

            ColumnLayout {
                anchors.centerIn: parent
                spacing: OD.Tokens.s.s1

                Text {
                    Layout.alignment: Qt.AlignHCenter
                    color: OD.Tokens.text
                    font.pixelSize: OD.Tokens.fs.title
                    text: root.previewing ? "■" : "▶"
                }
                Text {
                    Layout.alignment: Qt.AlignHCenter
                    color: root.previewing ? OD.Tokens.text : OD.Tokens.textMuted
                    font.family: OD.Tokens.mono
                    font.letterSpacing: OD.Tokens.tracking(OD.Tokens.fs.caption, OD.Tokens.ls.label)
                    font.pixelSize: OD.Tokens.fs.caption
                    font.weight: OD.Tokens.fw.semibold
                    text: root.previewing ? "STOP" : "PREVIEW"
                }
            }

            TapHandler {
                id: tap

                onTapped: root.toggleRequested()
            }
        }

        // ---- Waveforms ----------------------------------------------------
        Rectangle {
            Layout.fillHeight: true
            Layout.fillWidth: true
            clip: true
            color: OD.Tokens.lane

            Skin.WaveformDisplay {
                id: wave

                group: root.group
                height: OD.Tokens.layout.hWave
                visible: root.loaded
                width: parent.width
                y: OD.Tokens.s.s2
            }
            Skin.WaveformOverview {
                id: overview

                group: root.group
                height: root.hOverviewBig
                visible: root.loaded
                width: parent.width
                y: OD.Tokens.s.s2 + OD.Tokens.layout.hWave + OD.Tokens.s.s1
            }

            // Seek: tap or drag along the overview (one finger of its own,
            // so a thumb elsewhere doesn't get in the way).
            MultiPointTouchArea {
                anchors.fill: overview
                enabled: root.loaded
                maximumTouchPoints: 1
                mouseEnabled: true

                function seek(point) {
                    playposition.value = Math.max(0, Math.min(1, point.x / width));
                }

                onPressed: (points) => seek(points[0])
                onUpdated: (points) => seek(points[0])
            }

            // Hairline under the lane.
            Rectangle {
                anchors.bottom: parent.bottom
                color: OD.Tokens.line
                height: OD.Tokens.b1
                width: parent.width
            }

            // Tag: what is in the preview player, opaque like the deck tags.
            Rectangle {
                color: OD.Tokens.lane
                height: OD.Tokens.layout.hTag
                visible: root.loaded
                width: tagRow.implicitWidth + 2 * OD.Tokens.s.s2
                y: OD.Tokens.s.s2

                Row {
                    id: tagRow

                    anchors.centerIn: parent
                    spacing: OD.Tokens.s.s2

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: OD.Tokens.text
                        font.family: OD.Tokens.mono
                        font.pixelSize: OD.Tokens.fs.label
                        font.weight: OD.Tokens.fw.semibold
                        text: "PREVIEW"
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: OD.Tokens.textSecondary
                        elide: Text.ElideRight
                        font.family: OD.Tokens.mono
                        font.pixelSize: OD.Tokens.fs.label
                        font.weight: OD.Tokens.fw.semibold
                        text: [root.player?.currentTrack?.title, root.player?.currentTrack?.artist]
                            .filter(s => s).join(" · ")
                        width: Math.min(implicitWidth, root.width / 2)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: OD.Tokens.textSecondary
                        font.family: OD.Tokens.mono
                        font.pixelSize: OD.Tokens.fs.label
                        font.weight: OD.Tokens.fw.semibold
                        text: bpm.value.toFixed(2)
                    }
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        color: OD.Tokens.textMuted
                        font.family: OD.Tokens.mono
                        font.pixelSize: OD.Tokens.fs.label
                        font.weight: OD.Tokens.fw.semibold
                        text: Camelot.camelot(root.player?.currentTrack?.keyText)
                        visible: text !== ""
                    }
                }
            }

            // Time left, at the far edge.
            Rectangle {
                anchors.right: parent.right
                color: OD.Tokens.lane
                height: OD.Tokens.layout.hTag
                visible: root.loaded
                width: timeLeft.implicitWidth + 2 * OD.Tokens.s.s2
                y: OD.Tokens.s.s2

                Text {
                    id: timeLeft

                    anchors.centerIn: parent
                    color: OD.Tokens.textSecondary
                    font.family: OD.Tokens.mono
                    font.pixelSize: OD.Tokens.fs.label
                    font.weight: OD.Tokens.fw.semibold
                    text: "−" + root.timeText(duration.value * (1 - playposition.value))
                }
            }

            // Empty / drawing states.
            Text {
                anchors.centerIn: parent
                color: OD.Tokens.textMuted
                font.pixelSize: OD.Tokens.fs.label
                horizontalAlignment: Text.AlignHCenter
                text: !root.loaded
                    ? "Hold A or tap PREVIEW to hear the highlighted track in your headphones"
                    : "Drawing the waveform…"
                visible: !root.loaded || (root.analysing >= 0 && root.analysing < 1)
                width: parent.width - 2 * OD.Tokens.s.s4
                wrapMode: Text.WordWrap
            }
        }
    }
}
