import QtQuick
import "." as OD

// A vertical fader at a deck panel's outer edge (tempo, filter): a cap that
// is the only thing taking touch, over a track with a centre detent and end
// marks, under a head with a caption and readout that resets on a tap. The
// owner maps its control onto position (-1 bottom .. +1 top) and back.
Item {
    id: root

    required property int deckNumber
    property string caption
    property string readoutText
    property real position: 0
    property string topMark
    property string bottomMark
    property bool active: true

    // A drag asks for a new position; the owner writes its control (and may
    // snap it to the detent).
    signal moved(real position)
    signal reset()

    readonly property color accent: OD.Tokens.deckColor(deckNumber)
    // The cap stays inside the track (its edge, not its centre, stops at the
    // ends), so it is never clipped at full deflection.
    readonly property real trackTop: OD.Tokens.targetMin + OD.Tokens.s.s2

    implicitHeight: OD.Tokens.layout.hTempoTrack + OD.Tokens.targetMin + OD.Tokens.s.s2
    implicitWidth: OD.Tokens.layout.wTempo

    // Track.
    Rectangle {
        color: OD.Tokens.edge
        height: OD.Tokens.layout.hTempoTrack
        width: OD.Tokens.b2
        x: (root.width - width) / 2
        y: root.trackTop
    }
    // Centre detent.
    Rectangle {
        color: OD.Tokens.textSecondary
        height: OD.Tokens.b2
        width: OD.Tokens.s.s4
        x: (root.width - width) / 2
        y: root.trackTop + (OD.Tokens.layout.hTempoTrack - height) / 2
    }
    // End marks: the faster end is "+". A ground patch interrupts the track
    // behind each, so a "−" doesn't read as a "+" crossed by the line.
    Repeater {
        model: 2

        Rectangle {
            id: mark

            required property int index
            readonly property bool isTop: index === 0

            color: OD.Tokens.ground
            height: OD.Tokens.lh.label
            width: OD.Tokens.s.s5
            x: (root.width - width) / 2
            y: isTop ? root.trackTop + OD.Tokens.s.s1 :
                root.trackTop + OD.Tokens.layout.hTempoTrack - height - OD.Tokens.s.s1

            Text {
                anchors.fill: parent
                color: OD.Tokens.textMuted
                font.family: OD.Tokens.mono
                font.pixelSize: OD.Tokens.fs.label
                font.weight: OD.Tokens.fw.semibold
                horizontalAlignment: Text.AlignHCenter
                lineHeight: OD.Tokens.lh.label
                lineHeightMode: Text.FixedHeight
                text: mark.isTop ? root.topMark : root.bottomMark
            }
        }
    }

    // The cap is the only thing that takes touch: a press on the track does
    // nothing, because the thumbs grip the Deck right here and a stray touch
    // must not throw the tempo. Drags are relative to where the cap was.
    Rectangle {
        id: cap

        readonly property real travel: OD.Tokens.layout.hTempoTrack - OD.Tokens.targetMin
        readonly property bool moving: dragH.active
        readonly property real clamped: Math.max(-1, Math.min(1, root.position))
        property real startPosition: 0

        Accessible.name: root.caption + " deck " + root.deckNumber
        border.color: moving ? root.accent : capTap.pressed ? OD.Tokens.textSecondary : OD.Tokens.edge
        border.width: OD.Tokens.b1
        color: moving ? root.accent : capTap.pressed ? OD.Tokens.selected : OD.Tokens.raised
        enabled: root.active
        height: OD.Tokens.targetMin
        opacity: enabled ? 1 : OD.Tokens.opacityDisabled
        radius: OD.Tokens.r.r2
        width: OD.Tokens.targetMin
        x: (root.width - width) / 2
        // +1 at the top; the cap's edge, not its centre, meets the ends.
        y: root.trackTop + (1 - clamped) / 2 * travel
        z: 1 // covers the +/- end marks at the extremes

        Behavior on color { ColorAnimation { duration: OD.Tokens.durFast } }

        Repeater {
            model: 2

            Rectangle {
                id: bar

                required property int index

                color: cap.moving ? OD.Tokens.ground : OD.Tokens.textSecondary
                height: OD.Tokens.b2
                x: OD.Tokens.s.s3
                width: cap.width - 2 * OD.Tokens.s.s3
                y: bar.index === 0 ? cap.height / 2 - OD.Tokens.s.s1 : cap.height / 2 + OD.Tokens.b2
            }
        }
        // Passive: only feeds the pressed look before the drag starts.
        TapHandler { id: capTap }
        DragHandler {
            id: dragH

            target: null
            xAxis.enabled: false
            onActiveChanged: if (active) cap.startPosition = cap.clamped
            onActiveTranslationChanged: {
                if (!active)
                    return;
                root.moved(Math.max(-1, Math.min(1, cap.startPosition - 2 * activeTranslation.y / cap.travel)));
            }
        }
    }

    // Head: caption over the signed readout; a tap puts the tempo back to 0.
    Rectangle {
        id: head

        border.color: headTap.pressed ? OD.Tokens.textSecondary : OD.Tokens.edge
        border.width: OD.Tokens.b1
        color: headTap.pressed ? OD.Tokens.raised : OD.Tokens.panel
        enabled: root.active
        height: OD.Tokens.targetMin
        opacity: enabled ? 1 : OD.Tokens.opacityDisabled
        radius: OD.Tokens.r.r2
        width: OD.Tokens.layout.wTempo
        z: 1

        Accessible.name: root.caption + " " + readout.text + ", tap to reset"
        Accessible.role: Accessible.Button

        Behavior on color { ColorAnimation { duration: OD.Tokens.durFast } }

        Column {
            anchors.centerIn: parent

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                color: OD.Tokens.textMuted
                font.capitalization: Font.AllUppercase
                font.family: OD.Tokens.sans
                font.letterSpacing: OD.Tokens.tracking(OD.Tokens.fs.caption, OD.Tokens.ls.label)
                font.pixelSize: OD.Tokens.fs.caption
                font.weight: OD.Tokens.fw.semibold
                lineHeight: OD.Tokens.lh.caption
                lineHeightMode: Text.FixedHeight
                text: root.caption
            }
            Text {
                id: readout

                anchors.horizontalCenter: parent.horizontalCenter
                width: Math.min(implicitWidth, head.width - 2 * OD.Tokens.b2)
                color: OD.Tokens.text
                font.family: OD.Tokens.mono
                font.letterSpacing: OD.Tokens.tracking(OD.Tokens.fs.label, OD.Tokens.ls.tight)
                font.pixelSize: OD.Tokens.fs.label
                font.weight: OD.Tokens.fw.semibold
                fontSizeMode: Text.HorizontalFit
                lineHeight: OD.Tokens.lh.label
                lineHeightMode: Text.FixedHeight
                minimumPixelSize: OD.Tokens.fs.caption
                text: root.readoutText
            }
        }
        TapHandler {
            id: headTap

            onTapped: root.reset()
        }
    }
}
