import Mixxx 1.0 as Mixxx
import QtQuick
import "." as OD

// Per-deck tempo fader, one column in from the panel's outer edge: touch
// only, the gamepad has no tempo mapping by decision (sync is the
// controller's way to match BPM). `[ChannelN] rate` is -1..+1 across
// rateRange. Mixxx's default direction (rate_dir -1) puts the faster end at
// the bottom, which is Qt's natural vertical slider (+1 at the top = slower),
// so only the +/- end marks flip with rate_dir. Tap the head to reset.
OD.CapFader {
    id: root

    readonly property string group: "[Channel" + deckNumber + "]"
    // Unreadable (0) counts as Mixxx's default, inverted.
    readonly property bool plusAtBottom: rateDir.value <= 0
    readonly property real percent: (rateRatio.value - 1) * 100
    readonly property var player: Mixxx.PlayerManager.getPlayer(group)

    active: player ? player.isLoaded : false
    bottomMark: plusAtBottom ? "+" : "\u2212"
    caption: "Tempo"
    position: rate.value
    readoutText: (percent < 0 ? "−" : "+") + Math.abs(percent).toFixed(2) + "%"
    topMark: plusAtBottom ? "\u2212" : "+"

    // Snap to 0 within +-0.5 % so "dead centre" is easy to land.
    onMoved: (p) => rate.value = Math.abs(p * rateRange.value) < 0.005 ? 0 : p
    onReset: rate.value = 0

    Mixxx.ControlProxy { id: rate; group: root.group; key: "rate" }
    Mixxx.ControlProxy { id: rateRatio; group: root.group; key: "rate_ratio" }
    Mixxx.ControlProxy { id: rateRange; group: root.group; key: "rateRange" }
    Mixxx.ControlProxy { id: rateDir; group: root.group; key: "rate_dir" }
}
