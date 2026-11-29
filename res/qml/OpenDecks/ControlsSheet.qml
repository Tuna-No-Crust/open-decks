import QtQuick 2.12
import QtQuick.Controls
import QtQuick.Layouts
import "." as OD

// What the controller does, as a table over the screens (⋯ menu › Controls).
// It only shows; the controller keeps working underneath, and switching
// screens (View / Menu, or a tab) closes it.
//
// Keep in step with the header of res/controllers/Gamepad-DJ-scripts.js and
// the Controls section of the website.
Rectangle {
    id: root

    readonly property var performRows: [
        { c: "Stick, turn", a: "Jog. Playing: nudge. Paused: scrub. Vinyl mode: scratch." },
        { c: "Stick, click", a: "Play / pause." },
        { c: "L1 · R1", a: "Cue. On a playing deck, hold it for a moment. Tap while the stick holds the platter: set the cue right there." },
        { c: "L2 · R2", a: "FX pad by squeeze: on as you pull, further = up the pad's diagonal, off when you let go." },
        { c: "Trackpads", a: "FX pad: touch = on, slide = the effect's two axes, lift = off (unless Hold is on)." },
        { c: "X", a: "The sticks become the channel faders: push up / down." },
        { c: "A · B · Y", a: "The sticks become the low · mid · high EQ. Hold one and press another for both." },
        { c: "After X A B Y", a: "Flick a stick to the end to slam: fader open / shut, EQ kill / back to flat. The sticks are jogs again after 1.5 s at rest." },
        { c: "D-pad", a: "Perform: a cursor over the on-screen buttons, hot cues and loops included. A presses, B hides it." }
    ]
    readonly property var browseRows: [
        { c: "Left stick", a: "Up / down through the tracks; push further to go faster. The D-pad steps one at a time." },
        { c: "Right stick", a: "Up / down through the playlists." },
        { c: "L1 · R1", a: "Load the highlighted track to deck 1 · deck 2." },
        { c: "A, tap", a: "Load to an empty deck, else one that is stopped." },
        { c: "A, hold", a: "Preview in the headphones. The left stick scrubs it." }
    ]
    readonly property var everywhereRows: [
        { c: "View · Menu", a: "Previous · next screen." }
    ]

    color: OD.Tokens.ground
    visible: OD.UiState.controlsOpen

    // Nothing underneath gets a touch while the sheet is up.
    MouseArea {
        anchors.fill: parent
    }

    Flickable {
        id: flick

        anchors.fill: parent
        anchors.margins: OD.Tokens.s.s6
        boundsBehavior: Flickable.StopAtBounds
        clip: true
        contentHeight: content.implicitHeight
        contentWidth: width
        flickableDirection: Flickable.VerticalFlick

        ColumnLayout {
            id: content

            spacing: OD.Tokens.s.s5
            width: flick.width

            RowLayout {
                Layout.fillWidth: true
                spacing: OD.Tokens.s.s4

                Text {
                    color: OD.Tokens.text
                    font.family: OD.Tokens.sans
                    font.letterSpacing: OD.Tokens.tracking(OD.Tokens.fs.title, OD.Tokens.ls.title)
                    font.pixelSize: OD.Tokens.fs.title
                    font.weight: OD.Tokens.fw.bold
                    text: "Controls"
                }
                Text {
                    Layout.fillWidth: true
                    color: OD.Tokens.textMuted
                    font.family: OD.Tokens.sans
                    font.pixelSize: OD.Tokens.fs.label
                    text: "Left hand is deck 1, right hand is deck 2. DualSense: Cross = A, Circle = B, Square = X, Triangle = Y, Create = View, Options = Menu."
                    wrapMode: Text.WordWrap
                }
                Button {
                    id: closeButton

                    Accessible.name: "Close controls"
                    implicitHeight: OD.Tokens.targetPrimary
                    implicitWidth: OD.Tokens.layout.wRevert

                    onClicked: OD.UiState.controlsOpen = false

                    background: Rectangle {
                        border.color: closeButton.down ? OD.Tokens.textSecondary : OD.Tokens.edge
                        border.width: OD.Tokens.b1
                        color: closeButton.down ? OD.Tokens.raised : OD.Tokens.panel
                        radius: OD.Tokens.r.r2
                    }
                    contentItem: Text {
                        color: OD.Tokens.text
                        font.family: OD.Tokens.sans
                        font.pixelSize: OD.Tokens.fs.body
                        font.weight: OD.Tokens.fw.semibold
                        horizontalAlignment: Text.AlignHCenter
                        text: "Close"
                        verticalAlignment: Text.AlignVCenter
                    }
                }
            }

            RowLayout {
                Layout.fillWidth: true
                spacing: OD.Tokens.s.s7

                Group {
                    Layout.alignment: Qt.AlignTop
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    rows: root.performRows
                    title: "Perform · FX"
                }
                ColumnLayout {
                    Layout.alignment: Qt.AlignTop
                    Layout.fillWidth: true
                    Layout.preferredWidth: 1
                    spacing: OD.Tokens.s.s5

                    Group {
                        Layout.fillWidth: true
                        note: "Jog, play, cue, faders, EQ and FX are off on these screens."
                        rows: root.browseRows
                        title: "Library · Settings"
                    }
                    Group {
                        Layout.fillWidth: true
                        rows: root.everywhereRows
                        title: "Every screen"
                    }
                    Group {
                        Layout.fillWidth: true
                        note: "Everything that slides: tempo, filter, crossfader, cue level, the FX pads. Plus search and sort, drag to load and choosing effects."
                        rows: []
                        title: "On the touchscreen only"
                    }
                }
            }
        }
    }

    component Group: ColumnLayout {
        id: group

        property string title: ""
        property string note: ""
        property var rows: []

        spacing: 0

        Text {
            Layout.bottomMargin: OD.Tokens.s.s2
            color: OD.Tokens.textMuted
            font.capitalization: Font.AllUppercase
            font.family: OD.Tokens.sans
            font.letterSpacing: OD.Tokens.tracking(OD.Tokens.fs.label, OD.Tokens.ls.label)
            font.pixelSize: OD.Tokens.fs.label
            font.weight: OD.Tokens.fw.semibold
            text: group.title
        }
        Repeater {
            model: group.rows

            ColumnLayout {
                id: entry

                required property var modelData

                Layout.fillWidth: true
                spacing: 0

                Rectangle {
                    Layout.fillWidth: true
                    color: OD.Tokens.line
                    implicitHeight: OD.Tokens.b1
                }
                RowLayout {
                    Layout.bottomMargin: OD.Tokens.s.s2
                    Layout.fillWidth: true
                    Layout.topMargin: OD.Tokens.s.s2
                    spacing: OD.Tokens.s.s4

                    Text {
                        Layout.alignment: Qt.AlignTop
                        Layout.preferredWidth: OD.Tokens.layout.wRevert + OD.Tokens.s.s4
                        color: OD.Tokens.text
                        font.family: OD.Tokens.mono
                        font.pixelSize: OD.Tokens.fs.label
                        font.weight: OD.Tokens.fw.semibold
                        lineHeight: OD.Tokens.lh.label
                        lineHeightMode: Text.FixedHeight
                        text: entry.modelData.c
                    }
                    Text {
                        Layout.fillWidth: true
                        color: OD.Tokens.textSecondary
                        font.family: OD.Tokens.sans
                        font.pixelSize: OD.Tokens.fs.label
                        lineHeight: OD.Tokens.lh.label
                        lineHeightMode: Text.FixedHeight
                        text: entry.modelData.a
                        wrapMode: Text.WordWrap
                    }
                }
            }
        }
        Rectangle {
            Layout.fillWidth: true
            color: OD.Tokens.line
            implicitHeight: OD.Tokens.b1
        }
        Text {
            Layout.fillWidth: true
            Layout.topMargin: OD.Tokens.s.s2
            color: OD.Tokens.textSecondary
            font.family: OD.Tokens.sans
            font.pixelSize: OD.Tokens.fs.label
            lineHeight: OD.Tokens.lh.label
            lineHeightMode: Text.FixedHeight
            text: group.note
            visible: group.note !== ""
            wrapMode: Text.WordWrap
        }
    }
}
