pragma Singleton
import Mixxx 1.0 as Mixxx
import QtQuick 2.12
import "." as OD

// UI state shared between screens; focus is mirrored into a Mixxx control.
QtObject {
    // The crossfader lock is the same lock on the Perform and FX screens.
    property bool crossfaderLocked: true
    // The controls table (⋯ menu) is up over the screens.
    property bool controlsOpen: false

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

    // --- D-pad cursor (user, 2026-11-12: "make the dpad able to navigate
    // the controls in perform mode, just not the sliders"). The gamepad
    // script shows it ([OpenDecks] nav), steps it (nav_move) and presses the
    // control under it with A (nav_press); this side knows where things are.
    // Buttons that take part call navRegister(this) and implement
    // navPress(down); sliders don't. Only visible, enabled ones count, so a
    // screen's StackLayout page decides what can be reached. (Builds before
    // 2026-11-12 lack the controls: the cursor never shows.)
    readonly property bool navOn: navCtl.value > 0
    property Item navTarget: null
    property Item navHeld: null // pressed with A, waiting for its release
    property var navItems: []

    readonly property Mixxx.ControlProxy navControl: Mixxx.ControlProxy {
        id: navCtl

        group: "[OpenDecks]"
        key: "nav"

        onValueChanged: (v) => {
            if (v > 0) {
                if (!navReachable(navTarget))
                    navTarget = navHome();
            } else {
                navRelease();
            }
        }
    }
    readonly property Mixxx.ControlProxy navMoveControl: Mixxx.ControlProxy {
        group: "[OpenDecks]"
        key: "nav_move"

        // The script taps it to a direction and straight back to 0: act on
        // the signal's argument, the proxy's value may already be 0.
        onValueChanged: (v) => {
            if (v > 0)
                navMove(Math.round(v));
        }
    }
    readonly property Mixxx.ControlProxy navPressControl: Mixxx.ControlProxy {
        group: "[OpenDecks]"
        key: "nav_press"

        onValueChanged: (v) => {
            if (v > 0) {
                if (navOn && navReachable(navTarget)) {
                    navRelease();
                    navHeld = navTarget;
                    navHeld.navPress(true);
                }
            } else {
                navRelease();
            }
        }
    }

    function navRegister(item) {
        navItems.push(item);
    }
    function navUnregister(item) {
        navItems = navItems.filter((i) => i !== item);
        if (navHeld === item)
            navHeld = null;
        if (navTarget === item)
            navTarget = null;
    }
    function navRelease() {
        const held = navHeld;
        navHeld = null;
        if (held)
            held.navPress(false);
    }
    function navReachable(item) {
        return item !== null && item.visible && item.enabled && item.width > 0 &&
            navItems.indexOf(item) >= 0;
    }
    function navRect(item) {
        const p = item.mapToItem(null, 0, 0);
        return { x: p.x, y: p.y, w: item.width, h: item.height };
    }
    // Where the cursor appears: the focused deck's PLAY (deck 1's when no
    // deck is focused), else anything reachable.
    function navHome() {
        const reachable = navItems.filter(navReachable);
        const deck = focus === 2 ? 2 : 1;
        return reachable.find((i) => i.navHome === deck) ??
            reachable.find((i) => i.navHome > 0) ?? reachable[0] ?? null;
    }
    // One step: the nearest reachable control in that direction, preferring
    // ones that overlap the current one across the direction of travel (so
    // rows and grids step straight), then the shortest gap, then the least
    // sideways drift.
    function navMove(dir) {
        if (!navOn)
            return;
        if (!navReachable(navTarget)) {
            navTarget = navHome();
            return;
        }
        const c = navRect(navTarget);
        const horizontal = dir === 3 || dir === 4;
        const sign = dir === 2 || dir === 4 ? 1 : -1;
        let best = null;
        let bestScore = Infinity;
        for (const item of navItems) {
            if (item === navTarget || !navReachable(item))
                continue;
            const r = navRect(item);
            // Along the move: centre must lie ahead, gap = edge to edge.
            const ahead = horizontal ? (r.x + r.w / 2 - (c.x + c.w / 2)) * sign :
                (r.y + r.h / 2 - (c.y + c.h / 2)) * sign;
            if (ahead <= 1)
                continue;
            const gap = Math.max(0, horizontal ?
                (sign > 0 ? r.x - (c.x + c.w) : c.x - (r.x + r.w)) :
                (sign > 0 ? r.y - (c.y + c.h) : c.y - (r.y + r.h)));
            // Across the move: 0 when the two overlap.
            const a0 = horizontal ? c.y : c.x;
            const a1 = a0 + (horizontal ? c.h : c.w);
            const b0 = horizontal ? r.y : r.x;
            const b1 = b0 + (horizontal ? r.h : r.w);
            const apart = Math.max(0, b0 - a1, a0 - b1);
            const drift = Math.abs((b0 + b1) / 2 - (a0 + a1) / 2);
            const score = gap + 4 * apart + 0.25 * drift;
            if (score < bestScore) {
                bestScore = score;
                best = item;
            }
        }
        if (best) {
            navRelease();
            navTarget = best;
        }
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
