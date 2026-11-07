import Mixxx 1.0 as Mixxx
import QtQuick
import "." as OD

// Per-deck filter at the panel's very outer edge (user, 2026-11-06: easier
// to hit than the mixer's readout): Mixxx's quick-effect filter, one knob,
// `[QuickEffectRack1_[ChannelN]] super1` 0..1 with 0.5 = off. Up = high
// pass, down = low pass. Works with no track loaded, like the mixer. Tap the
// head to switch it off.
OD.CapFader {
    id: root

    readonly property string filterGroup: "[QuickEffectRack1_[Channel" + deckNumber + "]]"
    readonly property real amount: Math.round(Math.abs(position) * 100)

    bottomMark: "LP"
    caption: "Filter"
    position: (super1.value - 0.5) * 2
    readoutText: amount === 0 ? "OFF" : (position > 0 ? "HP " : "LP ") + amount
    topMark: "HP"

    // Snap to off within +-3 % so the centre is easy to land.
    onMoved: (p) => super1.value = Math.abs(p) < 0.03 ? 0.5 : 0.5 + p / 2
    onReset: super1.value = 0.5

    Mixxx.ControlProxy { id: super1; group: root.filterGroup; key: "super1" }
}
