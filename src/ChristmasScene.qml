import QtQuick

Item {
    id: s
    clip: true

    property real buildMinutes: 8          // set to 0.5 to test quickly
    property real slow: 0.45               // motion speed: smaller is slower
    readonly property real buildLen: buildMinutes * 60 * slow
    readonly property real u: width / 40   // scale with the bar width
    readonly property real maxPile: 46 * u

    property string phase: "build"
    property real t: 0                     // seconds in this phase
    property real pile: 0
    property real startPile: 0
    property real clock: 0
    property bool dark: true
    property bool treeUp: true

    function out(x) { return 1 - Math.pow(1 - Math.max(0, Math.min(1, x)), 3); }    // OutCubic
    function svg(w, h, body) {
        return "data:image/svg+xml;utf8," + encodeURIComponent(
            '<svg xmlns="http://www.w3.org/2000/svg" width="' + w * 8 + '" height="' + h * 8 +
            '" viewBox="0 0 ' + w + ' ' + h + '">' + body + '</svg>');
    }
    function ball(id, light, dark) {
        return '<radialGradient id="' + id + '" cx="35%" cy="30%" r="75%"><stop offset="0" stop-color="' +
            light + '"/><stop offset="1" stop-color="' + dark + '"/></radialGradient>';
    }

    readonly property string flakeSrc: {
        let p = "";
        for (let a = 0; a < 360; a += 60)
            p += '<path d="M10 10V1M10 4.5L7.8 2.5M10 4.5L12.2 2.5" transform="rotate(' + a + ' 10 10)"/>';
        return svg(20, 20, '<g stroke="' + (s.dark ? "#eef7ff" : "#5f8fc4") + '" stroke-width="1.3" fill="none" stroke-linecap="round">' + p + '</g>');
    }
    function giftSrc(front, side, top) {
        return svg(20, 20,
            '<path d="M2 7H14V19H2Z" fill="' + front + '"/><path d="M14 7L19 3V15L14 19Z" fill="' + side + '"/>' +
            '<path d="M2 7L7 3H19L14 7Z" fill="' + top + '"/>' +
            '<path d="M7 7H9.5V19H7ZM7 7L12 3H14.5L9.5 7Z" fill="#ffd95a"/>' +
            '<path d="M10 4C4 2 6-1 10 4C12-1 17 1 10 4Z" fill="#ffd95a" stroke="#c99a1d" stroke-width=".4"/>');
    }
    readonly property var gifts: [
        giftSrc("#d62839", "#8f1422", "#f26a75"), giftSrc("#2a9d8f", "#186158", "#62c7ba"),
        giftSrc("#7b5fc0", "#4b3585", "#a992e0"), giftSrc("#e9842c", "#a35412", "#f8ab62")
    ]
    readonly property string santaSrc: svg(40, 44,
        '<defs>' + ball("red", "#ff5a62", "#8d0f1d") + ball("sack", "#c08a55", "#5f3b1b") + ball("skin", "#ffd9bd", "#d9946f") + ball("beard", "#ffffff", "#bccbdc") + '</defs>' +
        '<ellipse cx="9" cy="28" rx="8.5" ry="10" fill="url(#sack)"/><path d="M8 19L14 23" stroke="#3f2710" stroke-width="2"/>' +
        '<path d="M12 24Q21 18 31 25L33 39Q22 43 11 39Z" fill="url(#red)"/>' +
        '<path d="M11 37Q22 42 33 37V40Q22 45 11 40Z" fill="url(#beard)"/>' +
        '<path d="M12 33Q22 36 32 33V36Q22 39 12 36Z" fill="#231a18"/><rect x="21" y="33.5" width="5" height="4" rx=".6" fill="#f5c542"/>' +
        '<circle cx="23" cy="16" r="7" fill="url(#skin)"/>' +
        '<path d="M15 17Q19 21 23 19Q28 21 31 16Q34 27 24 31Q14 28 15 17Z" fill="url(#beard)"/>' +
        '<circle cx="21" cy="14.5" r="1" fill="#2b1d18"/><circle cx="26.5" cy="14.5" r="1" fill="#2b1d18"/><circle cx="24" cy="17" r="1.7" fill="#e8897a"/>' +
        '<path d="M15 12Q17 0 27 3Q35 5 36 15Q31 8 31 12Z" fill="url(#red)"/>' +
        '<path d="M15 11Q23 7 31 11" stroke="#f2f6fb" stroke-width="3.6" fill="none" stroke-linecap="round"/><circle cx="36" cy="16" r="3" fill="url(#beard)"/>')
    readonly property string shovelSrc: svg(20, 34,
        '<path d="M10 3V24" stroke="#9a6a3c" stroke-width="2.4" stroke-linecap="round"/><path d="M6 3H14" stroke="#9a6a3c" stroke-width="2.4" stroke-linecap="round"/>' +
        '<path d="M4 23H16L15 33Q10 35 5 33Z" fill="#8fa3b3"/><path d="M4 23H10V34L5 33Z" fill="#c9d6e0"/>' +
        '<circle cx="10" cy="13" r="3" fill="#2f6b45"/>')
    readonly property string deerSrc: svg(40, 34,
        '<defs>' + ball("fur", "#c88c58", "#6b3f20") + '</defs>' +
        '<path d="M29 9L27 2M28 5L24 3M32 9L36 2M34 5L38 5" stroke="#d8b98c" stroke-width="1.6" fill="none" stroke-linecap="round"/>' +
        '<ellipse cx="17" cy="23" rx="12" ry="8" fill="url(#fur)"/><path d="M23 22L28 11L34 15L29 26Z" fill="url(#fur)"/>' +
        '<ellipse cx="32" cy="13" rx="6" ry="4.6" fill="url(#fur)"/><circle cx="38" cy="14" r="2" fill="#e3262f"/><circle cx="32" cy="11.5" r="1" fill="#1d130d"/>' +
        '<path d="M6 20L2 16L5 24Z" fill="#e8d3b5"/>')

    component Shadow: Rectangle {
        height: 4 * s.u; radius: height / 2; color: "#40618a"; opacity: 0.45
    }

    component Sprite: Image {
        sourceSize: Qt.size(width * 2, height * 2)
        smooth: true
    }

    // A walker whose legs swing while it moves
    component Walker: Item {
        id: w
        property string art
        property color leg: "#231a18"
        property var legX: []
        Shadow { x: w.width * 0.12; width: w.width * 0.76; y: w.height - height }
        property real legH: 8
        property bool walking: false
        property real bodyH: height - legH + 3
        Repeater {
            model: w.legX
            Rectangle {
                required property var modelData
                required property int index
                x: modelData * w.width; y: w.height - w.legH - 1
                width: 3 * s.u; height: w.legH; radius: width / 2; color: w.leg
                transformOrigin: Item.Top
                rotation: w.walking ? Math.sin(s.clock * 9 + index * Math.PI) * 26 : 0
            }
        }
        Sprite {
            source: w.art; width: w.width; height: w.bodyH
            y: w.walking ? -Math.abs(Math.sin(s.clock * 9)) * 1.5 * s.u : 0
        }
    }

    // Snow behind everything
    Repeater {
        id: flakes
        model: 14
        Sprite {
            required property int index
            property real depth: 0.35 + Math.random() * 0.65
            property real px: Math.random() * s.width
            source: s.flakeSrc
            width: (2 + 4 * depth) * s.u; height: width
            opacity: 0.35 + 0.6 * depth
            y: Math.random() * s.height
            x: px + Math.sin(s.clock * 0.7 + index) * 5 * depth - width / 2
            function step(dt) {
                y += (9 + 20 * depth) * dt;
                rotation += (index % 2 ? 20 : -20) * dt;
                if (y > s.height - s.pile * 0.8) { y = -width; px = Math.random() * s.width; }
            }
        }
    }

    Canvas {
        id: drift
        width: s.width; height: s.maxPile + 10 * s.u
        anchors.bottom: parent.bottom
        property int level: Math.round(s.pile * 2)
        onLevelChanged: requestPaint()
        onPaint: {
            const c = getContext("2d");
            c.reset();
            if (s.pile < 0.5) return;
            const top = height - s.pile, b = Math.min(s.pile, 7 * s.u);
            c.fillStyle = "#7f9dc0";            // far bank, in shade
            c.beginPath(); c.moveTo(0, height); c.lineTo(0, top - b * 0.9);
            c.quadraticCurveTo(width * 0.35, top - b * 1.6, width, top - b * 0.3);
            c.lineTo(width, height); c.fill();
            const g = c.createLinearGradient(0, top - b, 0, height);
            g.addColorStop(0, "#ffffff"); g.addColorStop(1, "#a9c3df");
            c.fillStyle = g;
            c.beginPath(); c.moveTo(0, height); c.lineTo(0, top + b * 0.3);
            c.bezierCurveTo(width * 0.15, top - b * 0.8, width * 0.35, top - b * 0.2, width * 0.5, top);
            c.bezierCurveTo(width * 0.65, top - b, width * 0.9, top - b * 0.5, width, top + b * 0.2);
            c.lineTo(width, height); c.fill();
        }
    }

    Item {                                   // tree: lights glow in dark theme, baubles in light
        id: tree
        visible: s.treeUp
        scale: s.treeUp ? 1 : 0.1
        transformOrigin: Item.Bottom
        Behavior on scale { NumberAnimation { duration: 2500; easing.type: Easing.OutBack } }
        width: 34 * s.u; height: 52 * s.u
        x: s.width - width
        y: s.height - s.pile * 0.8 - height + 2
        Sprite {
            anchors.fill: parent
            source: s.svg(34, 52, '<rect x="14" y="43" width="6" height="9" fill="#6b4426"/>' +
                '<path d="M17 20L33 45Q17 50 1 45Z" fill="#1f6b43"/><path d="M17 11L29 33Q17 37 5 33Z" fill="#278053"/>' +
                '<path d="M17 4L26 21Q17 24 8 21Z" fill="#33955f"/><path d="M17 20L33 45Q25 48 17 48ZM17 4L26 21L17 23Z" fill="#000" opacity=".18"/>' +
                '<path d="M17 0L18.6 4H23L19.5 6.6L21 11L17 8.4L13 11L14.5 6.6L11 4H15.4Z" fill="#ffd54a"/>')
        }
        Repeater {
            model: [[15,17],[22,19],[10,30],[19,27],[25,31],[7,42],[15,38],[23,43],[29,41],[17,45]]
            Item {
                required property var modelData
                required property int index
                readonly property color tint: ["#ff4d5e", "#ffd54a", "#4cc9f0", "#ff8fd0"][index % 4]
                readonly property real glow: 0.5 + 0.5 * Math.sin(s.clock * 4 + index * 1.7)
                x: modelData[0] * s.u; y: modelData[1] * s.u
                Rectangle { visible: s.dark; anchors.centerIn: parent; width: 8 * s.u; height: width; radius: width / 2; color: parent.tint; opacity: 0.35 * parent.glow }
                Rectangle { anchors.centerIn: parent; width: 2.8 * s.u; height: width; radius: width / 2; color: parent.tint; opacity: s.dark ? 0.4 + 0.6 * parent.glow : 1 }
            }
        }
    }

    Repeater {
        id: presents
        model: 6
        Sprite {
            required property int index
            property bool live: false
            property real vy: 0
            property real spin: 0
            Shadow {
                width: parent.width; y: parent.height - height / 2; z: -1
                visible: parent.vy === 0
            }
            source: s.gifts[index % 4]
            width: 11 * s.u; height: width
            x: (index % 2 ? 20 : 2) * s.u
            visible: live
            function reset() { live = false; }
            function step(dt) {
                if (!live) {
                    if (s.phase !== "build" || s.t < s.buildLen * (0.12 + index * 0.13)) return;
                    live = true; y = -height; vy = 0; spin = (Math.random() - 0.5) * 240; rotation = 0;
                }
                const floor = s.height - s.pile * 0.8 - height - Math.floor(index / 2) * 8 * s.u;
                vy += 420 * dt;
                y += vy * dt;
                if (y < floor) { rotation += spin * dt; return; }
                y = floor;
                vy = vy > 50 ? -vy * 0.38 : 0;          // bounce, then settle
                spin *= 0.4;
            }
        }
    }

    // Thrown snow
    Repeater {
        model: 7
        Rectangle {
            required property int index
            readonly property real p: (s.t * 1.1 + index * 0.035) % 1
            visible: s.phase === "shovel" && p < 0.6
            width: (3 + index % 3) * s.u; height: width; radius: width / 2; color: "#f3f9ff"
            x: s.width * 0.55 + p * s.width * 0.9 + index
            y: s.height - s.pile - 90 * p * s.u + 150 * p * p * s.u + index * 2
        }
    }

    readonly property real stay: phase === "shovel" ? 30 : 25
    Walker {
        id: santa                    // red one shovels, green one swaps gifts for a tree
        visible: s.phase === "shovel" || s.phase === "gifts"
        art: s.phase === "gifts" ? s.santaSrc.replace("ff5a62", "4fbf7a").replace("8d0f1d", "14573a") : s.santaSrc
        legX: [0.38, 0.6]; legH: 9 * s.u
        width: 36 * s.u; height: 46 * s.u
        walking: s.t < 9 || s.t > s.stay
        x: s.t < 9 ? -width + s.out(s.t / 9) * (width + 2 * s.u) : s.t > s.stay ? 2 * s.u + (s.t - s.stay) / 7 * s.width : 2 * s.u
        y: s.height - s.pile * 0.8 - height + 2
        Sprite {
            visible: s.phase === "shovel"
            source: s.shovelSrc
            width: 17 * s.u; height: 29 * s.u; x: 21 * s.u; y: 20 * s.u
            rotation: s.t > 9 && s.t < 30 ? -25 + Math.sin(s.t * 6) * 55 : -15
        }
    }
    Item {                           // the last Santa arrives by sleigh
        id: ride
        visible: s.phase === "greet"
        width: 40 * s.u; height: 40 * s.u
        x: s.t < 9 ? -width * (1 - s.out(s.t / 9)) : s.t > 18 ? (s.t - 18) / 8 * s.width : 0
        y: s.height - height - 2
        Sprite { source: s.santaSrc; width: 24 * s.u; height: 27 * s.u; y: 5 * s.u }
        Sprite {
            y: 24 * s.u; width: 26 * s.u; height: 16 * s.u
            source: s.svg(26, 16, '<path d="M2 2Q4 9 10 8H24Q24 13 18 13H7Q1 12 2 2Z" fill="#b3202e"/><path d="M3 15H21Q26 15 25 10" stroke="#e8c15a" stroke-width="1.6" fill="none"/>')
        }
        Sprite { source: s.deerSrc; x: 20 * s.u; y: 20 * s.u; width: 20 * s.u; height: 17 * s.u }
    }
    Rectangle {                      // speech bubble
        visible: s.phase === "greet" && s.t > 9 && s.t < 18
        width: s.width - 2; height: hello.height + 6 * s.u; radius: 6 * s.u
        x: 1; y: ride.y - height - 3 * s.u
        color: s.dark ? "#f4f7fb" : "#2b3a52"
        Text {
            id: hello
            anchors.centerIn: parent
            text: "Merry\nChristmas!"; horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 7 * s.u; color: s.dark ? "#1d2b40" : "white"
        }
    }

    function go(next) { phase = next; t = 0; startPile = pile; }

    Timer { interval: 33; repeat: true; property real frameTime: 0.033;
        running: s.visible && s.height > 0
        onTriggered: {
            const dt = Math.min(frameTime, 0.05) * s.slow;
            s.clock += dt; s.t += dt;
            if (s.phase === "build") {
                s.pile = s.maxPile * Math.min(1, s.t / s.buildLen);
                if (s.t > s.buildLen + 3) s.go("shovel");
            } else if (s.phase === "shovel") {
                s.pile = s.startPile * (1 - Math.max(0, Math.min(1, (s.t - 9) / 20)));
                if (s.t > 27) s.treeUp = false;
                if (s.t > 37) s.go("gifts");
            } else if (s.phase === "gifts") {
                for (let i = 0; i < presents.count; i++)
                    if (s.t > 10 + (5 - i) * 2) presents.itemAt(i).live = false;
                if (s.t > 22) s.treeUp = true;
                if (s.t > 33) s.go("greet");
            } else if (s.t > 26) {
                s.go("build");
            }
            for (let i = 0; i < flakes.count; i++) flakes.itemAt(i).step(dt);
            if (s.phase === "build" || s.phase === "shovel")
                for (let i = 0; i < presents.count; i++) presents.itemAt(i).step(dt);
        }
    }
}
