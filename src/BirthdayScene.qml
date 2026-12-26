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
    readonly property var cols: ["#ef476f", "#ffd166", "#06d6a0", "#4cc9f0", "#b185ff"]
    readonly property bool lit: t > 16 && t < 34
    readonly property string cake: svg(36, 34,
        '<ellipse cx="18" cy="31" rx="18" ry="3" fill="#c9d3e0"/>' +
        '<path d="M3 20V29Q18 35 33 29V20Z" fill="#8a4b32"/><ellipse cx="18" cy="20" rx="15" ry="4" fill="#fff3d6"/>' +
        '<path d="M3 20Q6 27 9 21Q12 28 16 23Q20 29 23 23Q27 28 29 21Q31 25 33 20" fill="#fff3d6"/>' +
        '<path d="M8 10V19Q18 23 28 19V10Z" fill="#f28ca6"/><path d="M18 10H28V19Q23 21 18 21Z" fill="#d96785"/><ellipse cx="18" cy="10" rx="10" ry="3" fill="#ffe3ea"/>' +
        '<circle cx="9" cy="26" r="1.3" fill="#ffd166"/><circle cx="18" cy="28" r="1.3" fill="#4cc9f0"/><circle cx="27" cy="26" r="1.3" fill="#06d6a0"/>')

    Repeater {                             // bunting
        model: 6
        Rectangle {
            required property int index
            width: 7 * s.u; height: width; rotation: 45; color: s.cols[index % 5]
            x: index * 7 * s.u; y: (6 + Math.sin(index / 5 * Math.PI) * 7) * s.u - (1 - s.k(0, 5)) * 30 * s.u
        }
    }
    Repeater {                             // balloons
        model: 6
        Item {
            required property int index
            readonly property real p: (s.clock * 0.022 + index / 6) % 1
            x: (2 + index * 13 % 30) * s.u + Math.sin(s.clock + index) * 3 * s.u
            y: s.floorY - p * (s.floorY + 30 * s.u)
            Rectangle { x: 4.5 * s.u; y: 11 * s.u; width: 0.5 * s.u; height: 14 * s.u; color: "#9aa7bd" }
            Rectangle {
                width: 10 * s.u; height: 12 * s.u; radius: width / 2; color: s.cols[index % 5]
                Rectangle { x: 2 * s.u; y: 2 * s.u; width: 2.5 * s.u; height: 4 * s.u; radius: width / 2; color: "white"; opacity: 0.55 }
            }
        }
    }
    Repeater {                             // confetti once the candles are blown out
        model: 40
        Rectangle {
            required property int index
            readonly property real p: Math.max(0, s.t - 34 - index % 8 * 0.3) * (0.07 + index % 5 * 0.012)
            visible: s.t > 34 && p < 1
            width: 2.5 * s.u; height: 4 * s.u; color: s.cols[index % 5]
            x: (index * 17 % 38) * s.u + Math.sin(s.clock * 2 + index) * 2 * s.u
            y: p * s.floorY; rotation: s.clock * 120 + index * 40
        }
    }
    Item {                                 // cake slides in, candles light one by one
        id: table
        width: 36 * s.u; height: 34 * s.u
        x: -width + s.k(6, 14) * (width + 2 * s.u) + s.k(64, 72) * 42 * s.u
        y: s.floorY - height
        Sprite { source: s.cake; anchors.fill: parent }
        Repeater {
            model: 3
            Item {
                required property int index
                x: (12 + index * 5.5) * s.u
                Rectangle { y: 2 * s.u; width: 1.6 * s.u; height: 9 * s.u; color: s.cols[index + 1] }
                Rectangle {
                    visible: s.lit && s.t > 16 + index * 2
                    x: -3.2 * s.u; y: -6 * s.u; width: 8 * s.u; height: width; radius: width / 2; color: "#ffd166"; opacity: s.dark ? 0.3 : 0.15
                }
                Rectangle {
                    visible: s.lit && s.t > 16 + index * 2
                    x: -0.6 * s.u; y: -3.5 * s.u; width: 2.8 * s.u; height: (5 + Math.sin(s.clock * 11 + index)) * s.u; radius: width / 2; color: "#ffbe0b"
                }
                Rectangle {                // smoke
                    readonly property real p: s.k(34, 39)
                    visible: p > 0 && p < 1
                    y: (-4 - p * 18) * s.u; x: Math.sin(p * 9 + index) * 3 * s.u
                    width: (2 + p * 3) * s.u; height: width; radius: width / 2; color: "#b8c2d3"; opacity: 1 - p
                }
            }
        }
    }
    Bubble {
        y: table.y - height - 16 * s.u
        text: s.t > 24 && s.t < 33 ? "Make a wish!" : s.t > 36 && s.t < 46 ? "Happy birthday!" : s.t > 48 && s.t < 60 ? "Have a great day" : ""
    }
    Timer { interval: 33; repeat: true; property real frameTime: 0.033;
        running: s.visible
        onTriggered: {
            const dt = Math.min(frameTime, 0.05) * s.speed;
            s.clock += dt; s.t = (s.t + dt) % 76;
        }
    }
}
