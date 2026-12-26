import QtQuick

// A side-view person with jointed arms and legs. 20u wide, 40u tall, faces right when facing = 1.
Item {
    id: p
    property real u: 1
    property bool girl: false
    property color shirt: girl ? "#f7f4ff" : "#3f6fb5"
    property color pants: girl ? skin : "#2c3654"
    property int facing: 1
    property string pose: "stand"      // stand, walk, kneel, offer, sit, light, cheer, dance
    property real gait: 0
    readonly property real stride: isFinite(gait) ? gait : 0   // never feed NaN to a spring
                 // step cycle in radians, driven by distance walked
    readonly property color skin: "#e9b48c"

    width: 20 * u; height: 40 * u
    transform: Scale { origin.x: p.width / 2; xScale: p.facing }

    readonly property bool moving: pose === "walk" || pose === "dance"
    readonly property real amp: pose === "walk" ? 1 : pose === "dance" ? 0.4 : 0
    // [hipA, kneeA, hipB, kneeB, shoulderA, elbowA, shoulderB, elbowB, lean, drop]
    readonly property var still: ({
        kneel: [-90, 90, 0, 90, -70, -20, 10, -10, 4, 8],
        sit:   [-88, 86, -80, 80, -20, -60, -28, -55, -3, 8],
        light: [-35, 60, 5, 25, -55, -5, 20, -20, 30, 2.5],
        cheer: [-6, 4, 8, 2, -155, -15, -170, -10, -4, 0],
        offer: [-4, 2, 6, 2, -65, -30, 8, -10, 2, 0],
        stand: [-4, 3, 5, 2, 4, -10, -4, -8, 0, 0]
    })
    function at(i) { return (still[pose] || still.stand)[i]; }
    function hip(g) { return -26 * Math.sin(g) * amp; }
    function knee(g) { return (4 + 55 * Math.max(0, Math.cos(g))) * amp; }

    component Joint: NumberAnimation { duration: 450; easing.type: Easing.InOutQuad }
    component Limb: Item {             // upper and lower part, bending at the joint
        id: limb
        property real swing: 0
        property real bend: 0
        property real len: 8 * p.u
        property real thick: 3 * p.u
        property color upper
        property color lower
        property color end
        property bool foot: false
        rotation: swing
        Behavior on swing { enabled: !p.moving; Joint {} }
        Rectangle { x: -width / 2; y: -width / 2; width: limb.thick; height: limb.len + width; radius: width / 2; color: limb.upper; antialiasing: true }
        Item {
            y: limb.len
            rotation: limb.bend
            Behavior on rotation { enabled: !p.moving; Joint {} }
            Rectangle { x: -width / 2; y: -width / 2; width: limb.thick * 0.85; height: limb.len + width; radius: width / 2; color: limb.lower; antialiasing: true }
            Rectangle {
                x: limb.foot ? -limb.thick / 2 : -width / 2; y: limb.len - height / 2
                width: limb.foot ? 4.5 * p.u : 2.4 * p.u; height: limb.foot ? 2.2 * p.u : width
                radius: height / 2; color: limb.end
            }
        }
    }

    Item {                             // the hips: everything hangs from here
        id: body
        x: 10 * p.u
        property real drop: p.at(9)
        Behavior on drop { enabled: !p.moving; Joint {} }
        y: (23 + drop) * p.u - Math.abs(Math.cos(p.gait)) * 1.1 * p.u * p.amp

        Limb {                         // far leg
            foot: true; upper: Qt.darker(p.pants, 1.3); lower: upper; end: "#1b1b22"
            swing: p.moving ? p.hip(p.gait + Math.PI) : p.at(2); bend: p.moving ? p.knee(p.gait + Math.PI) : p.at(3)
        }
        Item {                         // upper body
            rotation: p.pose === "walk" ? 4 : p.at(8)
            Behavior on rotation { Joint {} }
            Limb {                     // far arm
                y: -10 * p.u; len: 6 * p.u; thick: 2.4 * p.u; upper: Qt.darker(p.shirt, 1.3); lower: p.skin; end: p.skin
                swing: p.pose === "walk" ? 22 * Math.sin(p.gait) : p.pose === "dance" ? -75 : p.at(6)
                bend: p.pose === "walk" ? -18 : p.pose === "dance" ? -30 : p.at(7)
            }
            Rectangle { x: -3 * p.u; y: -12 * p.u; width: 6 * p.u; height: 13 * p.u; radius: 3 * p.u; color: p.shirt }
            Image {                    // long white gown, shorter when the legs bend
                visible: p.girl
                readonly property bool bent: p.pose === "sit" || p.pose === "kneel"
                x: -8 * p.u; y: -5 * p.u; width: 16 * p.u; height: (bent ? 13 : 20) * p.u
                sourceSize: Qt.size(128, 160)
                source: "data:image/svg+xml;utf8," + encodeURIComponent('<svg xmlns="http://www.w3.org/2000/svg" width="128" height="160" viewBox="0 0 16 20"><path d="M5.5 0H10.5Q12 10 16 19Q8 21 0 19Q4 10 5.5 0Z" fill="#f7f4ff"/><path d="M8 3Q10 12 12 19.6M8 3Q6 12 5 19.8" stroke="#c4bbe6" stroke-width=".7" fill="none"/><path d="M5.5 4H10.5" stroke="#b9a7f0" stroke-width="1.2"/></svg>')
                transformOrigin: Item.Top
                rotation: bent ? -30 : p.moving ? Math.sin(p.stride) * 5 : 0
                Behavior on rotation { SpringAnimation { spring: 3; damping: 0.25; mass: 1 } }
            }
            Rectangle {                // long hair behind the head
                rotation: p.moving ? Math.sin(p.stride * 2) * 9 : 0
                transformOrigin: Item.Top
                Behavior on rotation { SpringAnimation { spring: 2.5; damping: 0.18; mass: 0.8 } }
                visible: p.girl; x: -7.5 * p.u; y: -21 * p.u; width: 9.5 * p.u; height: 27 * p.u; radius: 4 * p.u; color: "#4a2a1d"
            }
            Rectangle { x: -p.u; y: -14 * p.u; width: 2.5 * p.u; height: 3 * p.u; color: p.skin }
            Rectangle {                // head
                x: -3.5 * p.u; y: -21 * p.u; width: 8 * p.u; height: width; radius: width / 2; color: p.skin
                Rectangle { x: -0.3 * p.u; y: -0.5 * p.u; width: 8 * p.u; height: 3.8 * p.u; radius: 2 * p.u; color: p.girl ? "#4a2a1d" : "#2c1d17" }
                Rectangle { x: -0.3 * p.u; y: p.u; width: 3 * p.u; height: 4 * p.u; radius: 1.5 * p.u; color: p.girl ? "#4a2a1d" : "#2c1d17" }
                Rectangle { x: 5.6 * p.u; y: 3.6 * p.u; width: 1.1 * p.u; height: 1.4 * p.u; radius: width / 2; color: "#24160f" }
                Rectangle { x: 7.3 * p.u; y: 4.4 * p.u; width: 1.6 * p.u; height: 1.4 * p.u; radius: width / 2; color: p.skin }
                Rectangle { x: 5.3 * p.u; y: 6 * p.u; width: 1.8 * p.u; height: 0.6 * p.u; color: "#a3483c" }
            }
            Rectangle { visible: p.girl; x: -2.5 * p.u; y: -23 * p.u; width: 4 * p.u; height: 3 * p.u; radius: 1.5 * p.u; color: "#ffd166" }
            Limb {                     // near arm
                y: -10 * p.u; len: 6 * p.u; thick: 2.6 * p.u; upper: p.shirt; lower: p.skin; end: p.skin
                swing: p.pose === "walk" ? -22 * Math.sin(p.gait) : p.pose === "dance" ? -95 : p.at(4)
                bend: p.pose === "walk" ? -22 : p.pose === "dance" ? -20 : p.at(5)
            }
        }
        Limb {                         // near leg
            foot: true; upper: p.pants; lower: p.pants; end: "#2a2a33"
            swing: p.moving ? p.hip(p.gait) : p.at(0); bend: p.moving ? p.knee(p.gait) : p.at(1)
        }
    }
}
