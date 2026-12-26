import QtQuick

Item {
    id: s
    clip: true
    property bool dark: true
    property real clock: 0
    property real lift: 345
    readonly property real u: width / 40
    function svg(w, h, body) {
        return "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="' + w * 8 +
            '" height="' + h * 8 + '" viewBox="0 0 ' + w + ' ' + h + '">' + body + '</svg>');
    }
    component Art: Image { sourceSize: Qt.size(width * 2, height * 2) }

    Rectangle { x: 8 * s.u; y: s.height * 0.12; width: 24 * s.u; height: width; radius: width / 2; color: "#ffe9a8"; opacity: 0.85 }
    Repeater {                             // bats
        model: 5
        Art {
            required property int index
            readonly property real p: (s.clock * (0.07 + index * 0.012) + index * 0.23) % 1
            width: (13 + index % 3 * 3) * s.u; height: width / 2
            x: p * (s.width + width) - width
            y: s.height * (0.1 + index * 0.11) + Math.sin(s.clock * 2 + index * 2) * 9 * s.u
            source: s.svg(20, 10, '<path d="M10 3L11 1L12 4Q16 0 20 3Q17 4 17 8Q15 5 13 7Q11 5 10 9Q9 5 7 7Q5 5 3 8Q3 4 0 3Q4 0 8 4L9 1Z" fill="#8b6fd1"/>')
            transform: Scale { origin.y: height / 2; yScale: 0.55 + 0.45 * Math.abs(Math.sin(s.clock * 9 + index)) }
        }
    }
    Art {                                  // ghost
        width: 22 * s.u; height: 27 * s.u
        x: 9 * s.u + Math.sin(s.clock * 0.7) * 9 * s.u
        y: s.height - s.lift - 85 * s.u + Math.sin(s.clock * 1.4) * 6 * s.u
        rotation: Math.cos(s.clock * 0.7) * 8; opacity: 0.9
        source: s.svg(20, 25, '<path d="M2 23V10Q2 1 10 1Q18 1 18 10V23L15 20L12.5 24L10 20L7.5 24L5 20Z" fill="#f4f2ff"/><ellipse cx="7" cy="9" rx="1.6" ry="2.4" fill="#241d3b"/><ellipse cx="13" cy="9" rx="1.6" ry="2.4" fill="#241d3b"/><ellipse cx="10" cy="15" rx="2" ry="2.6" fill="#241d3b"/>')
    }
    Repeater {                             // flickering pumpkins
        model: [[0, 19], [21, 17], [11, 23]]
        Item {
            required property var modelData
            required property int index
            x: modelData[0] * s.u; width: modelData[1] * s.u; height: width
            y: s.height - s.lift - height
            Rectangle {
                anchors.centerIn: parent; width: parent.width * 1.3; height: width; radius: width / 2
                color: "#ff9a2e"; opacity: 0.14 + 0.08 * Math.sin(s.clock * 8 + index * 2) * Math.sin(s.clock * 5)
            }
            Art {
                anchors.fill: parent
                source: s.svg(20, 20, '<path d="M9 6Q8 2 12 1L13 3Q11 3 11 6Z" fill="#4f8a43"/><ellipse cx="10" cy="12.5" rx="9.5" ry="7" fill="#e8701a"/><ellipse cx="10" cy="12.5" rx="4.5" ry="7" fill="#ff9130"/><path d="M5 10L8 10L6.5 8ZM12 10H15L13.5 8ZM4.5 13Q10 19 15.5 13L13 14.5L11.5 13.5L10 15L8.5 13.5L7 14.5Z" fill="#ffe27a"/>')
            }
        }
    }
    Timer { interval: 33; repeat: true; property real frameTime: 0.033; running: s.visible; onTriggered: s.clock += Math.min(frameTime, 0.05) }
}
