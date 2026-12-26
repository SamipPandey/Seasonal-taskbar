import QtQuick

Item {
    id: s
    clip: true
    property bool dark: true
    readonly property real u: width / 40
    property real heap: 0                  // how high the next flower lands
    property real t: 0                     // seconds into this round
    readonly property real fallFor: 360    // new flowers for 6 minutes, then the rest settle

    function svg(body) {
        return "data:image/svg+xml;utf8," + encodeURIComponent(
            '<svg xmlns="http://www.w3.org/2000/svg" width="160" height="160" viewBox="0 0 20 20">' + body + '</svg>');
    }
    function bloom(petal, middle) {
        let p = "";
        for (let a = 0; a < 360; a += 72)
            p += '<ellipse cx="10" cy="5.5" rx="3.8" ry="5" fill="' + petal + '" transform="rotate(' + a + ' 10 10)"/>';
        return svg(p + '<circle cx="10" cy="10" r="3" fill="' + middle + '"/>');
    }
    readonly property var flowers: [
        svg('<path d="M10 18C-4 9 4 -1 10 6C16 -1 24 9 10 18Z" fill="#ff4f7d"/>'),
        svg('<path d="M10 18C-4 9 4 -1 10 6C16 -1 24 9 10 18Z" fill="#ff9dbb"/>'),
        svg('<circle cx="10" cy="10" r="9" fill="#c2183c"/><path d="M3 9Q10 0 17 9Q14 18 8 16Q2 13 6 8Q10 4 14 8Q15 13 11 14Q7 14 8 10Q10 7 12 10" stroke="#ff6f8b" stroke-width="1.5" fill="none" stroke-linecap="round"/>'),
        bloom("#ffb7cf", "#ffd166"), bloom("#f6f1ff", "#f2b63c"), bloom("#c4a7ff", "#ffe08a"),
        svg('<path d="M10 2C18 4 18 15 10 19C2 15 2 4 10 2Z" fill="#e8365d"/><path d="M10 2C18 4 18 15 10 19Z" fill="#b51f45"/>')
    ]

    Repeater {
        id: petals
        model: 30
        Image {
            required property int index
            property real wait: index * 3        // seconds before falling again
            property real rest: 0                  // seconds spent on the pile
            property bool landed: false
            property real px: 0
            property real speed: 0
            source: s.flowers[index % 7]
            width: (index % 7 === 6 ? 7 : 8 + index % 3 * 2) * s.u; height: width
            sourceSize: Qt.size(48, 48)
            visible: false

            function step(dt) {
                if (wait > 0) {
                    wait -= dt;
                    if (wait > 0 || s.t > s.fallFor) return;
                    px = Math.random() * (s.width - width); y = -height;
                    speed = 9 + Math.random() * 6; rest = 0; landed = false; opacity = 1; visible = true;
                }
                if (!landed) {
                    y += speed * dt;
                    x = px + Math.sin(y / 34 + index) * 5 * s.u;
                    rotation += (index % 2 ? 14 : -14) * dt;
                    const floor = s.height - height - s.heap;
                    if (y >= floor) { y = floor; landed = true; s.heap = Math.min(30 * s.u, s.heap + 2 * s.u); }
                } else {
                    rest += dt;
                    opacity = 1 - Math.max(0, rest - 40) / 30;  // lie for 40 s, then fade over 30 s
                    if (opacity <= 0) { visible = false; wait = 2 + Math.random() * 10; }
                }
            }
        }
    }
    Timer {
        interval: 33; repeat: true; running: s.visible && s.height > 0
        onTriggered: {
            s.t += 0.033;
            if (s.t > 480) s.t = 0;
            s.heap = Math.max(0, s.heap - 0.033 * 0.35 * s.u);
            for (let i = 0; i < petals.count; i++) petals.itemAt(i).step(0.033);
        }
    }
}
