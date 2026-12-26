import QtQuick

Item {
    id: s
    clip: true
    property var words: ["Happy", "New", "Year"]
    property string year: ""
    property bool dark: true
    property real t: 0
    property real clock: 0
    property real lift: 345               // where the greeting sits, pixels from the bottom
    property real menLift: 4              // where the men walk
    readonly property real u: width / 40
    readonly property var cols: ["#ff5d73", "#ffb703", "#2ec4b6"]
    function k(a, b) { return Math.max(0, Math.min(1, (t - a) / (b - a))); }

    FontLoader { id: script; source: "GreatVibes-Regular.ttf" }

    readonly property string lantern: "data:image/svg+xml;utf8," + encodeURIComponent(
        '<svg xmlns="http://www.w3.org/2000/svg" width="128" height="176" viewBox="0 0 16 22">' +
        '<defs><radialGradient id="g" cx="50%" cy="80%" r="75%"><stop offset="0" stop-color="#fff6c2"/><stop offset=".45" stop-color="#ffb13b"/><stop offset="1" stop-color="#d9481f"/></radialGradient></defs>' +
        '<path d="M2 8Q2 1 8 1Q14 1 14 8L12 19H4Z" fill="url(#g)"/><path d="M8 1V19M4.5 3Q4 10 5.5 19M11.5 3Q12 10 10.5 19" stroke="#b83a1a" stroke-width=".35" fill="none" opacity=".6"/>' +
        '<path d="M4 19H12" stroke="#6b3a1c" stroke-width="1.2"/><ellipse cx="8" cy="20" rx="1.6" ry="1.8" fill="#ffe27a"/></svg>')

    Repeater {                             // Kongming lanterns
        model: 6
        Item {
            required property int index
            readonly property real p: Math.max(0, (s.t - 4 - index * 2.6) / (20 + index % 3 * 3))
            width: (10 + index % 3 * 3) * s.u; height: width * 1.375
            visible: p > 0 && p < 1
            x: (2 + index * 11 % 27) * s.u + Math.sin(s.clock * 0.8 + index * 2) * 4 * s.u
            y: s.height - s.menLift - height - p * (s.height - s.menLift)
            opacity: Math.min(1, p * 12) * Math.min(1, (1 - p) * 5)
            Rectangle {                    // warm glow
                anchors.centerIn: parent; width: parent.width * 1.8; height: width; radius: width / 2
                color: "#ff9d2e"; opacity: 0.14 + 0.05 * Math.sin(s.clock * 7 + parent.index)
            }
            Image { anchors.fill: parent; source: s.lantern; sourceSize: Qt.size(64, 88) }
        }
    }
    Repeater {
        model: 3
        Item {
            id: g
            required property int index
            readonly property real q: s.t - index * 2.5          // one after another
            readonly property bool fromLeft: index !== 2
            readonly property real rise: Math.max(0, Math.min(1, (q - 4.5) / 4))
            readonly property real burst: Math.max(0, Math.min(1, (q - 8.5) / 3))
            readonly property real rocketX: (8 + index * 11) * s.u
            readonly property real skyY: s.height - s.lift - (175 - index * 36) * s.u

            Person {
                u: s.u * 0.9
                shirt: s.cols[g.index]
                visible: g.q > 0
                x: g.index * 11 * s.u + (g.fromLeft ? -1 : 1) * (1 - Math.max(0, Math.min(1, g.q / 3))) * (s.width + 4 * s.u)
                y: s.height - s.menLift - height
                facing: g.fromLeft ? 1 : -1
                gait: s.u > 0 ? x / (9 * s.u) * Math.PI : 0
                pose: g.q < 3 ? "walk" : g.q < 4.5 ? "light" : g.q < 8.5 ? "stand" : "cheer"
            }
            Item {                         // rocket
                visible: g.q > 3 && g.rise < 1
                x: g.rocketX
                y: s.height - s.menLift - 18 * s.u - (s.height - s.menLift - 18 * s.u - g.skyY) * g.rise * (2 - g.rise)
                Rectangle { width: 3 * s.u; height: 10 * s.u; radius: width / 2; color: s.cols[g.index] }
                Rectangle { x: s.u; y: 10 * s.u; width: s.u; height: 6 * s.u; color: "#b08d57" }
                Rectangle { visible: g.q > 4.5; y: 16 * s.u; width: 3 * s.u; height: (5 + 3 * Math.sin(s.clock * 25)) * s.u; radius: width / 2; color: "#ffd166" }
            }
            Repeater {                     // burst
                model: 18
                Rectangle {
                    required property int index
                    readonly property real a: index * Math.PI / 9
                    readonly property real reach: (index % 2 ? 1 : 0.6) * Math.sqrt(g.burst)
                    visible: g.burst > 0 && g.burst < 1
                    width: 2.6 * s.u; height: width; radius: width / 2
                    color: index % 2 ? s.cols[g.index] : "#ffe08a"
                    opacity: 1 - g.burst
                    x: g.rocketX + Math.cos(a) * 19 * s.u * reach
                    y: g.skyY + Math.sin(a) * 26 * s.u * reach + 20 * s.u * g.burst * g.burst
                }
            }
        }
    }
    Column {                               // the greeting, in the clear space above the men
        width: s.width
        y: s.height - s.lift - 48 * s.u - height
        spacing: -3 * s.u
        Repeater {
            model: 3
            Text {
                required property int index
                text: s.words[index]
                width: s.width; horizontalAlignment: Text.AlignHCenter
                font.family: script.name; font.pixelSize: 19 * s.u
                fontSizeMode: Text.HorizontalFit; minimumPixelSize: 8
                color: s.dark ? "#fff1c9" : "#6b3f00"
                style: Text.Outline; styleColor: s.dark ? "#1b1530" : "#ffffff"
                opacity: s.k(9 + index * 2.5, 10.5 + index * 2.5) * (1 - s.k(43, 45))
                scale: 0.6 + 0.4 * s.k(9 + index * 2.5, 10.5 + index * 2.5)
            }
        }
    }
    Text {
        text: s.year
        anchors.horizontalCenter: parent.horizontalCenter
        y: s.height - s.lift - 46 * s.u
        font.pixelSize: 11 * s.u; font.bold: true; color: "#ffb703"
        opacity: s.k(16, 17) * (1 - s.k(43, 45))
    }
    Timer {
        interval: 33; repeat: true; running: s.visible
        onTriggered: { s.clock += 0.033; s.t = (s.t + 0.033) % 48; }
    }
}
