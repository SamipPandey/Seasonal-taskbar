import QtQuick

Item {
    id: s
    clip: true
    readonly property real u: width / 40
    property bool dark: true
    property real t: 0
    property real clock: 0
    property real speed: 0.8               // smaller is slower
    function k(a, b) { const x = Math.max(0, Math.min(1, (t - a) / (b - a))); return x * x * (3 - 2 * x); }
    function svg(w, h, body) {
        return "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="' + w * 8 +
            '" height="' + h * 8 + '" viewBox="0 0 ' + w + ' ' + h + '">' + body + '</svg>');
    }
    component Sprite: Image { sourceSize: Qt.size(width * 2, height * 2) }
    component Bubble: Rectangle {
        property alias text: label.text
        visible: text !== ""
        x: 1; width: s.width - 2; height: label.height + 5 * s.u; radius: 6 * s.u
        color: s.dark ? "#f4f7fb" : "#2b3a52"
        Text {
            id: label
            width: parent.width - 3; anchors.centerIn: parent
            wrapMode: Text.WordWrap; horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 7 * s.u; color: s.dark ? "#1d2b40" : "white"
        }
    }

    readonly property real floorY: height - 3 * u
    readonly property string shiva: svg(32, 40,
        '<path d="M26 3V38" stroke="#e9c46a" stroke-width="1.4"/><path d="M22 2Q22 10 26 10Q30 10 30 2M26 0V10" stroke="#e9c46a" stroke-width="1.4" fill="none"/>' +
        '<ellipse cx="14" cy="34" rx="12" ry="5" fill="#d98b2b"/><path d="M5 33L8 35M13 36L15 39M20 33L22 35" stroke="#4a2c12" stroke-width="1.3"/>' +
        '<path d="M8 19Q14 16 20 19L19 31H9Z" fill="#6fa8dc"/><path d="M14 18L20 19L19 31H14Z" fill="#4f86bd"/>' +
        '<path d="M8 20Q4 27 11 30M20 20Q23 23 26 22" stroke="#6fa8dc" stroke-width="3" fill="none" stroke-linecap="round"/>' +
        '<path d="M9 30H19L22 35H6Z" fill="#d98b2b"/><circle cx="14" cy="11" r="6" fill="#7fb8e8"/>' +
        '<path d="M8 10Q7 3 14 4Q21 3 20 10Q17 6.5 14 7Q11 6.5 8 10Z" fill="#3a2a22"/><circle cx="14" cy="3" r="3" fill="#3a2a22"/>' +
        '<path d="M18 2Q22 4 19 8Q23 6 21 2Z" fill="#fdf6d8"/><ellipse cx="14" cy="8.4" rx=".6" ry="1.2" fill="#d62839"/>' +
        '<path d="M11 11.5Q12 12.6 13 11.5M15 11.5Q16 12.6 17 11.5" stroke="#1d2b40" stroke-width=".7" fill="none"/>' +
        '<path d="M9 17Q14 22 19 17Q22 15 21 13" stroke="#3f7d4a" stroke-width="1.6" fill="none"/>')
    readonly property string nandi: svg(36, 28,
        '<path d="M5 14Q1 16 3 23" stroke="#cfd5de" stroke-width="1.6" fill="none"/><ellipse cx="17" cy="17" rx="13" ry="8" fill="#eef1f6"/>' +
        '<path d="M6 20Q17 28 29 20Q22 25 6 20Z" fill="#b9c1cf"/><ellipse cx="14" cy="10" rx="6" ry="4" fill="#eef1f6"/>' +
        '<path d="M11 10Q17 8 22 12L20 19Q15 17 11 18Z" fill="#c0392b"/><circle cx="29" cy="12" r="6.5" fill="#eef1f6"/>' +
        '<path d="M26 7Q23 2 26 1M32 7Q35 2 32 1" stroke="#c9a15a" stroke-width="1.8" fill="none" stroke-linecap="round"/>' +
        '<ellipse cx="32" cy="15" rx="4" ry="3" fill="#e8b4a8"/><circle cx="29" cy="11" r="1" fill="#222"/>' +
        '<path d="M24 17Q28 21 31 18" stroke="#e9c46a" stroke-width="1.3" fill="none"/><circle cx="27" cy="21" r="2" fill="#f5c542"/>')
    readonly property bool resting: t > 14 && t < 62

    Repeater {                             // bel leaves
        model: 7
        Item {
            id: leaf
            required property int index
            readonly property real p: (s.clock * 0.025 + index / 7) % 1
            x: (5 + index * 11 % 30) * s.u + Math.sin(s.clock * 0.8 + index) * 4 * s.u
            y: p * (s.floorY - 20 * s.u); rotation: Math.sin(s.clock + index) * 40
            opacity: s.k(14, 20) * (1 - s.k(58, 64))
            Repeater {
                model: 3
                Rectangle { required property int index; x: (index - 1) * 2.8 * s.u; y: index === 1 ? -2 * s.u : 0; width: 3 * s.u; height: 5 * s.u; radius: width / 2; rotation: (index - 1) * 35; color: "#6a994e" }
            }
        }
    }
    Repeater {                             // Om rising while he meditates
        model: 3
        Text {
            required property int index
            readonly property real p: (s.clock * 0.08 + index / 3) % 1
            text: "ॐ"; font.pixelSize: (8 + p * 8) * s.u; color: s.dark ? "#cfe8ff" : "#31577d"
            anchors.horizontalCenter: parent.horizontalCenter
            y: s.floorY - 70 * s.u - p * 90 * s.u
            opacity: s.k(20, 24) * (1 - s.k(56, 62)) * Math.sin(p * Math.PI)
        }
    }
    Rectangle {                            // halo
        visible: s.resting
        width: 26 * s.u; height: width; radius: width / 2; color: "#8fd3ff"
        x: god.x + god.width * 0.44 - width / 2; y: god.y
        opacity: (s.dark ? 0.22 : 0.14) * (1 + 0.3 * Math.sin(s.clock * 2))
    }
    Sprite {
        id: god
        source: s.shiva; width: 32 * s.u; height: 40 * s.u
        x: -width + s.k(3, 14) * (width + 4 * s.u) + s.k(66, 76) * 44 * s.u
        y: s.floorY - height - 25 * s.u - (s.resting ? Math.sin(s.clock * 1.5) * 2 * s.u : Math.abs(Math.sin(s.clock * 5)) * 2 * s.u)
    }
    Sprite {
        source: s.nandi; width: 36 * s.u; height: 28 * s.u
        x: -width + s.k(0, 11) * (width + 2 * s.u) + s.k(64, 74) * 44 * s.u
        y: s.floorY - height - (s.resting ? 0 : Math.abs(Math.sin(s.clock * 5)) * 2 * s.u)
        rotation: s.resting ? Math.sin(s.clock * 0.9) * 2 : 0
    }
    Timer { interval: 33; repeat: true; property real frameTime: 0.033;
        running: s.visible
        onTriggered: {
            const dt = Math.min(frameTime, 0.05) * s.speed;
            s.clock += dt; s.t = (s.t + dt) % 80;
        }
    }
}
