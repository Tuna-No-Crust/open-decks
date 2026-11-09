pragma Singleton
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "." as OD

// UI state shared between screens; focus is mirrored into a Mixxx control.
QtObject {
    // The crossfader lock is the same lock on the Perform and FX screens.
    property bool crossfaderLocked: true

    // What the thumbs last touched: 0 none, 1 deck 1, 2 deck 2, 3 the top bar.
    // Lives in the [OpenDecks] focus control so the gamepad mapping can read it
    // (nudge target, tab switching) and set it (deck used from the controller).
    property alias focus: focusCtl.value
    readonly property Mixxx.ControlProxy focusControl: Mixxx.ControlProxy {
        id: focusCtl

        group: "[OpenDecks]"
        key: "focus"
    }

    // What the gamepad's sticks are armed for (tap A / B / Y / X, combos
    // allowed): bits 1 low EQ, 2 mid, 4 high, 8 channel fader; 0 = jog. The
    // mixer lights those controls up. (Builds before 2026-11-05 lack the
    // control: always 0.)
    readonly property int pick: pickCtl.value
    readonly property Mixxx.ControlProxy pickControl: Mixxx.ControlProxy {
        id: pickCtl

        group: "[OpenDecks]"
        key: "pick"
    }
    function picked(bit) {
        return (pick & bit) !== 0;
    }

    function focusDeck(deckNumber) {
        focusControl.value = deckNumber;
    }

    // Headphone cue level starts low on every launch (user, 2026-10-26: "cue
    // should default to 30, never start at the loudest"). 0.3 of the slider
    // is about -6 dB; Mixxx would otherwise restore whatever was last set.
    // (A QML hot reload re-creates this singleton and resets it too.)
    readonly property Mixxx.ControlProxy headGain: Mixxx.ControlProxy {
        group: "[Master]"
        key: "headGain"
    }
    // Keys are shown in Camelot everywhere, so sort them that way too
    // (user, 2026-11-08: "add sort by key"): Mixxx sorts the KEY column in
    // the order of the key notation, which is Traditional by default (C, Am,
    // G, Em…). Lancelot (KeyUtils::KeyNotation 3) = Camelot: 1A, 1B, 2A…
    // The control isn't saved, so the classic UI keeps its own notation;
    // deck key texts then arrive as "8A", which camelot.js passes through.
    readonly property Mixxx.ControlProxy keyNotation: Mixxx.ControlProxy {
        group: "[Library]"
        key: "key_notation"
    }
    readonly property int kKeyNotationLancelot: 3
    Component.onCompleted: {
        headGain.parameter = 0.3;
        keyNotation.value = kKeyNotationLancelot;
    }

    // A short on-screen notice, shown by the app shell's toast.
    signal notice(string message, color accent)

    function notify(message, accent) {
        notice(message, accent || OD.Tokens.text);
    }
}
