import QtQuick
import qs.services

Item {
    id: root

    // Set to a scene name to test it, e.g. "christmas". Leave "" for the calendar.
    property string preview: ""

    // Fixed dates use "MM-dd". Moving festivals use "yyyy-MM-dd": update them each year.
    readonly property var events: [
        ["01-01", "01-01", "newyear"],
        ["02-14", "02-14", "valentine"],
        ["2027-03-06", "2027-03-06", "shivaratri"],
        ["03-14", "03-14", "piday"],
        ["2027-03-21", "2027-03-22", "holi"],
        ["03-22", "03-22", "water"],
        ["2027-04-14", "2027-04-14", "nepalinewyear"],
        ["2027-04-15", "2027-04-15", "ramnavami"],
        ["2027-05-20", "2027-05-20", "buddha"],
        ["2027-01-15", "2027-01-15", "birthday"],
        ["2027-08-17", "2027-08-17", "janai"],
        ["2027-10-01", "2027-10-01", "dashain"],
        ["2027-10-09", "2027-10-14", "dashain"],
        ["2027-10-29", "2027-10-31", "tihar"],
        ["10-25", "10-31", "halloween"],
        ["12-25", "12-25", "christmas"]
    ]

    property var today: []
    property real started: Date.now()
    readonly property real cycle: 40
    readonly property real slow: 0.5       // motion speed for all other days
    readonly property bool dark: !Colours.light
    readonly property var hourly: []

    // [seconds playing, seconds resting]. Events not listed here never rest.
    readonly property var breaks: ({
        valentine: [480, 420], newyear: [46, 1800], nepalinewyear: [46, 1800],
        birthday: [95, 1800], shivaratri: [100, 1800], halloween: [120, 1800],
        piday: [80, 1800], holi: [80, 1800], water: [80, 1800],
        ramnavami: [80, 1800], buddha: [80, 1800], janai: [80, 1800]
    })
    readonly property real born: Date.now()
    function awake(name) {
        const rule = breaks[name];
        return !rule || (Date.now() - born) / 1000 % (rule[0] + rule[1]) < rule[0];
    }

    function refresh() {
        const full = Qt.formatDate(new Date(), "yyyy-MM-dd");
        const found = events.filter(e => {
            const d = e[0].length === 5 ? full.slice(5) : full;
            return d >= e[0] && d <= e[1];
        }).map(e => e[2]).filter(n => awake(n));
        if (found.join() !== today.join())
            today = found;
    }
    Component.onCompleted: refresh()
    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.refresh() }
    Timer {
        interval: 50
        repeat: true
        running: root.visible && !root.xmas && root.party === "" && root.cast === "" && (root.preview !== "" || root.today.length > 0)
        onTriggered: canvas.requestPaint()
    }

    // Christmas has its own scene file
    readonly property bool xmas: preview === "christmas" || (preview === "" && today.indexOf("christmas") >= 0)
    Loader {
        anchors.fill: parent
        active: root.xmas
        source: "ChristmasScene.qml"
        onLoaded: item.dark = Qt.binding(() => root.dark)
    }

    readonly property string party: {
        const list = preview ? [preview] : today;
        return list.indexOf("newyear") >= 0 ? "newyear" : list.indexOf("nepalinewyear") >= 0 ? "nepalinewyear" : "";
    }
    Loader {
        anchors.fill: parent
        active: root.party !== ""
        source: "NewYearScene.qml"
        onLoaded: {
            item.dark = Qt.binding(() => root.dark);
            const nepali = root.party === "nepalinewyear", d = new Date();
            if (nepali) item.words = ["नयाँ", "वर्ष", "२०८४"];
            else item.year = String(d.getFullYear() + (d.getMonth() === 11 ? 1 : 0));
        }
    }

    readonly property string cast: {
        const list = preview ? [preview] : today;
        return list.indexOf("valentine") >= 0 ? "valentine" : list.indexOf("birthday") >= 0 ? "birthday"
             : list.indexOf("shivaratri") >= 0 ? "shivaratri" : "";
    }
    Loader {
        anchors.fill: parent
        active: root.cast !== ""
        source: root.cast === "shivaratri" ? "ShivaScene.qml" : root.cast === "birthday" ? "BirthdayScene.qml" : "ValentineScene.qml"
        onLoaded: {
            item.dark = Qt.binding(() => root.dark);
        }
    }

    // shares 31 October with Tihar by taking alternate minutes
    property int minute: new Date().getMinutes()
    Timer { interval: 5000; running: true; repeat: true; onTriggered: root.minute = new Date().getMinutes() }
    readonly property bool spooky: preview === "halloween" || (preview === "" && today.indexOf("halloween") >= 0
        && (today.indexOf("tihar") < 0 || minute % 2 === 0))
    Loader { anchors.fill: parent; active: root.spooky; source: "HalloweenScene.qml" }

    Canvas {
        id: canvas
        visible: !root.spooky && !root.xmas && root.party === "" && root.cast === ""
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative
        property color ink: root.dark ? "white" : "#3f5f80"

        // Repeatable pseudo-random number from 0 to 1
        function r(i) { const v = Math.sin(i * 127.1 + 3.7) * 43758.5453; return v - Math.floor(v); }
        // Progress from 0 to 1 between seconds a and b
        function k(t, a, b) { return Math.max(0, Math.min(1, (t - a) / (b - a))); }
        function dot(c, x, y, s, col) { c.fillStyle = col; c.beginPath(); c.arc(x, y, Math.max(0, s), 0, 2 * Math.PI); c.fill(); }
        function poly(c, col, p) {
            c.fillStyle = col; c.beginPath(); c.moveTo(p[0], p[1]);
            for (let i = 2; i < p.length; i += 2) c.lineTo(p[i], p[i + 1]);
            c.closePath(); c.fill();
        }
        function line(c, col, w, p) {
            c.strokeStyle = col; c.lineWidth = w; c.beginPath(); c.moveTo(p[0], p[1]);
            for (let i = 2; i < p.length; i += 2) c.lineTo(p[i], p[i + 1]);
            c.stroke();
        }
        function say(c, s, x, y, size, col) {
            c.fillStyle = col; c.font = "bold " + Math.round(size) + "px sans-serif";
            c.textAlign = "center"; c.fillText(s, x, y);
        }
        function heart(c, x, y, s, col) {
            c.fillStyle = col; c.beginPath(); c.moveTo(x, y + s);
            c.bezierCurveTo(x - s * 1.8, y - s * 0.3, x - s * 0.6, y - s * 1.3, x, y - s * 0.3);
            c.bezierCurveTo(x + s * 0.6, y - s * 1.3, x + s * 1.8, y - s * 0.3, x, y + s);
            c.fill();
        }
        // Things drifting down (dir 1) or up (dir -1)
        function drift(c, t, n, speed, dir, draw) {
            for (let i = 0; i < n; i++) {
                const span = height + 40;
                const d = (r(i) * span + t * speed * (0.6 + r(i + 50))) % span;
                draw(r(i + 9) * width + Math.sin(t + i) * 3, dir > 0 ? d - 20 : height + 20 - d, i);
            }
        }
        function fireworks(c, t) {
            const cols = ["#ffd166", "#ef476f", "#06d6a0", "#4cc9f0"];
            for (let b = 0; b < 3; b++) {
                const n = Math.floor((t + b * 0.9) / 2.7), p = ((t + b * 0.9) % 2.7) / 2.7;
                const x = width / 2, y = height * (0.1 + 0.7 * r(n * 3 + b));
                if (p < 0.35) dot(c, x, height - (height - y) * (p / 0.35), 2, canvas.ink);
                else for (let i = 0; i < 12; i++) {
                    const q = (p - 0.35) / 0.65, a = i * Math.PI / 6;
                    c.globalAlpha = 1 - q;
                    dot(c, x + Math.cos(a) * q * width * 0.55, y + Math.sin(a) * q * 30 + q * q * 20, 1.8, cols[(n + b) % 4]);
                    c.globalAlpha = 1;
                }
            }
        }

        function santa(c, x, y, wave, sack) {
            dot(c, x - 9, y + 4, 4 + sack * 6, "#8d5a2b");
            poly(c, "#d62839", [x - 8, y + 2, x + 8, y + 2, x + 10, y + 18, x - 10, y + 18]);
            line(c, "#222", 3, [x - 9, y + 11, x + 9, y + 11]);
            line(c, "#d62839", 4, [x + 6, y + 5, x + 14, y - 1 + wave * 5]);
            dot(c, x, y - 4, 6, "#f2c29b");
            poly(c, canvas.ink, [x - 6, y - 3, x + 6, y - 3, x, y + 9]);
            poly(c, "#d62839", [x - 7, y - 8, x + 7, y - 8, x + 8, y - 20]);
            line(c, canvas.ink, 3, [x - 7, y - 8, x + 7, y - 8]);
            dot(c, x + 8, y - 20, 2.5, canvas.ink);
            dot(c, x - 2, y - 5, 1, "#222"); dot(c, x + 2, y - 5, 1, "#222");
        }

        function christmas(c, t) {
            const w = width, h = height;
            const left = 1 - k(t, 24, 29);
            const pile = 30 * k(t, 1, 18) * left;
            c.globalAlpha = 0.85;
            drift(c, t, t < 22 ? 24 : 8, 30, 1, (x, y, i) => dot(c, x, y, 1 + r(i) * 1.5, canvas.ink));
            if (pile > 0.5) {
                c.fillStyle = canvas.ink; c.beginPath(); c.moveTo(0, h);
                c.lineTo(0, h - pile);
                c.quadraticCurveTo(w * 0.3, h - pile * 1.5, w * 0.55, h - pile);
                c.quadraticCurveTo(w * 0.8, h - pile * 0.6, w, h - pile);
                c.lineTo(w, h); c.fill();
            }
            c.globalAlpha = 1;
            const spots = [[0.28, 0], [0.72, 0], [0.5, 15], [0.35, 28]];
            const cols = ["#d62839", "#2a9d8f", "#f4a261", "#8e7dbe"];
            for (let i = 0; i < 4; i++) {
                const fall = k(t, 8 + i * 2.5, 10.5 + i * 2.5), s = 13 * left;
                if (fall === 0 || s < 1) continue;
                const x = w * spots[i][0] - s / 2, rest = h - pile - spots[i][1] - s;
                const y = -20 + (rest + 20) * fall * fall;
                c.fillStyle = cols[i]; c.fillRect(x, y, s, s);
                line(c, "#ffe8a3", 2, [x + s / 2, y, x + s / 2, y + s]);
                line(c, "#ffe8a3", 2, [x, y + s / 2, x + s, y + s / 2]);
            }
            if (t > 19 && t < 37) {
                const stand = h - 90;
                const y = t < 33 ? -30 + (stand + 30) * k(t, 19, 24) : stand - (stand + 40) * k(t, 33, 37);
                const sweeping = t > 24 && t < 29;
                santa(c, w / 2 + (sweeping ? Math.sin(t * 7) * 5 : 0), y, Math.sin(t * 9), k(t, 24, 29));
                if (t > 29 && t < 33) say(c, "Byee!", w / 2, y - 28, w * 0.27, canvas.ink);
            }
        }

        function valentine(c, t) {
            drift(c, t, 12, 28, -1, (x, y, i) => heart(c, x, y, 3 + r(i) * 3, i % 2 ? "#ff5d8f" : "#ffb3c6"));
            const meet = k(t % 12, 0, 6), y = height * 0.5;
            heart(c, width / 2 - 4, y - (1 - meet) * height * 0.3, 7, "#ff2e63");
            heart(c, width / 2 + 4, y + (1 - meet) * height * 0.3, 7, "#ff7096");
        }

        function shivaratri(c, t) {
            const x = width / 2, y = height - 60;
            c.globalAlpha = 0.7 * k(t, 0, 6);
            line(c, "#e9c46a", 1.5, [x, y - 10, x, y + 26]);
            line(c, "#e9c46a", 1.5, [x - 6, y - 10, x - 5, y, x, y + 3, x + 5, y, x + 6, y - 10]);
            say(c, "ॐ", x, y + 46, width * 0.35, root.dark ? "#cfe8ff" : "#31577d");
            c.globalAlpha = 1;
        }

        function piday(c, t) {
            const digits = "314159265358979323846264338327950288";
            drift(c, t, 14, 35, 1, (x, y, i) => say(c, digits[i], x, y, 11, "#80ed99"));
            say(c, "π", width / 2, height * 0.55, width * (0.5 + 0.1 * Math.sin(t * 2)), "#ffd166");
        }

        function holi(c, t) {
            const cols = ["#ff006e", "#ffbe0b", "#3a86ff", "#06d6a0", "#8338ec"];
            const wash = k(t, 30, 37) * height;
            for (let i = 0; i < 22 && i < t; i++) {
                const x = r(i + 3) * width, y = r(i + 17) * height, g = k(t, i, i + 0.6);
                if (y < wash) continue;
                c.globalAlpha = 0.55;
                for (let j = 0; j < 7; j++)
                    dot(c, x + (r(i * 7 + j) - 0.5) * 26 * g, y + (r(i * 11 + j) - 0.5) * 26 * g, (2 + r(j + i) * 5) * g, cols[i % 5]);
                c.globalAlpha = 1;
            }
            if (t > 30 && t < 37) line(c, "#90e0ef", 3, [0, wash, width / 2, wash + 6, width, wash]);
        }

        function water(c, t) {
            const level = height - 120 * k(t, 0, 15) * (1 - k(t, 32, 38));
            c.globalAlpha = 0.6;
            drift(c, t, 8, 90, 1, (x, y) => { if (y < level) { dot(c, x, y, 2, "#48cae4"); poly(c, "#48cae4", [x - 2, y, x + 2, y, x, y - 6]); } });
            const p = [0, height];
            for (let x = 0; x <= width; x += 4) p.push(x, level + Math.sin(x / 7 + t * 3) * 3);
            p.push(width, height);
            poly(c, "#0096c7", p);
            c.globalAlpha = 1;
            const fx = (t * 12) % (width + 30) - 15, fy = level + 25;
            if (height - fy > 8) { dot(c, fx, fy, 4, "#ffb703"); poly(c, "#ffb703", [fx - 3, fy, fx - 10, fy - 4, fx - 10, fy + 4]); }
        }

        function nepalinewyear(c, t) {
            fireworks(c, t);
            const y = height - 80 * k(t, 0, 8) + 20;
            for (let i = 0; i < 12; i++) {
                const a = i * Math.PI / 6 + t * 0.3;
                line(c, "#ffb703", 2, [width / 2 + Math.cos(a) * 12, y + Math.sin(a) * 12, width / 2 + Math.cos(a) * 18, y + Math.sin(a) * 18]);
            }
            dot(c, width / 2, y, 10, "#fb8500");
            say(c, "२०८४", width / 2, height * 0.3, width * 0.32, "#ffd166");
        }

        function ramnavami(c, t) {
            drift(c, t, 6, 12, 1, (x, y) => dot(c, x, y, 1.8, "#ffbf69"));
            const x = width / 2, y = height - 40;
            c.strokeStyle = "#d4a373"; c.lineWidth = 1.5; c.beginPath();
            c.arc(x, y + 14, 14, Math.PI * 1.15, Math.PI * 1.85); c.stroke();
            line(c, canvas.ink, 1, [x, y - 8, x, y + 16]);
        }

        function buddha(c, t) {
            const x = width / 2, y = height * 0.6, open = k(t % 30, 0, 9);
            dot(c, x, height * 0.18, 12, "#fdf0c2");
            for (let i = -3; i <= 3; i++) {
                const a = -Math.PI / 2 + i * 0.42 * open, l = 20 - Math.abs(i) * 1.5;
                const tx = x + Math.cos(a) * l, ty = y + Math.sin(a) * l;
                poly(c, i % 2 ? "#ffafcc" : "#ff8fab", [x, y, (x + tx) / 2 - 4, (y + ty) / 2, tx, ty, (x + tx) / 2 + 4, (y + ty) / 2]);
            }
            drift(c, t, 8, 10, -1, (px, py) => dot(c, px, py, 1.5, "#ffe8a3"));
        }

        function janai(c, t) {
            const x = width / 2, y = height - 50, g = k(t, 0, 8);
            line(c, "#ffd60a", 1.5, [x - 16 * g, y, x + 16 * g, y]);
            for (let j = 0; j < 8; j++) dot(c, x + Math.cos(j * Math.PI / 4 + t * 0.3) * 6 * g, y + Math.sin(j * Math.PI / 4 + t * 0.3) * 6 * g, 2.2, "#e63946");
            dot(c, x, y, 3 * g, "#ffb703");
        }

        function dashain(c, t) {
            const cols = ["#e63946", "#ffb703", "#4cc9f0"];
            for (let i = 0; i < 3; i++) {
                const x = width / 2 + Math.sin(t * 0.9 + i * 2) * width * 0.22, y = height * (0.15 + i * 0.22) + Math.sin(t * 1.3 + i) * 14;
                poly(c, cols[i], [x, y - 11, x + 9, y, x, y + 13, x - 9, y]);
                line(c, canvas.ink, 1, [x, y + 13, x + Math.sin(t * 3 + i) * 5, y + 24, x - Math.sin(t * 3 + i) * 5, y + 36]);
            }
            const g = 34 * k(t, 2, 16);
            for (let i = 0; i < 11; i++)
                line(c, "#d9ed92", 1.8, [3 + i * (width - 6) / 10, height, 3 + i * (width - 6) / 10 + Math.sin(t + i) * 3, height - g * (0.6 + r(i) * 0.4)]);
            const fall = k(t, 18, 21);
            if (fall > 0) dot(c, width / 2, -10 + (height * 0.82 + 10) * fall * fall, 6, "#d00000");
        }

        function tihar(c, t) {
            for (let i = 0; i < 3; i++) {
                const x = 8 + i * (width - 16) / 2, y = height - 12;
                poly(c, "#a4522d", [x - 5, y, x + 5, y, x + 3, y + 4, x - 3, y + 4]);
                if (t < 2 + i * 2) continue;
                c.globalAlpha = root.dark ? 0.25 : 0.08; dot(c, x, y - 4, 7, "#ffd166"); c.globalAlpha = 1;
                poly(c, "#ffbe0b", [x - 2, y - 1, x, y - 7 - Math.sin(t * 6 + i), x + 2, y - 1, x, y + 1]);
            }
        }

        function yomari(c, t) {
            dot(c, width / 2, height * 0.15, 13, "#fff3b0");
            drift(c, t, 10, 16, 1, (x, y) => dot(c, x, y, 1.5, "#e9c46a"));
            const x = width / 2;
            for (let i = 0; i < 3; i++) {
                const base = height - 20 - i * 34, fall = k(t, 2 + i * 3, 4 + i * 3);
                if (fall === 0) continue;
                const y = -30 + (base + 30) * fall * fall;
                poly(c, "#f8edd9", [x, y - 20, x + 6, y - 6, x + 11, y + 2, x + 6, y + 9, x, y + 11, x - 6, y + 9, x - 11, y + 2, x - 6, y - 6]);
                for (let j = 0; j < 2; j++) {
                    const s = (t * 0.6 + j * 0.5 + i * 0.2) % 1;
                    c.globalAlpha = (1 - s) * 0.5 * (fall === 1 ? 1 : 0);
                    dot(c, x + Math.sin(s * 6 + j) * 5, y - 22 - s * 18, 2.5, canvas.ink);
                    c.globalAlpha = 1;
                }
            }
        }

        function birthday(c, t) {
            const cols = ["#ef476f", "#ffd166", "#06d6a0", "#4cc9f0"];
            drift(c, t, 20, 25, 1, (x, y, i) => { c.fillStyle = cols[i % 4]; c.fillRect(x, y, 4, 3); });
            drift(c, t, 5, 30, -1, (x, y, i) => { dot(c, x, y, 8, cols[i % 4]); line(c, canvas.ink, 0.8, [x, y + 8, x + 2, y + 22]); });
            const x = width / 2, y = height - 30;
            c.fillStyle = "#f4978e"; c.fillRect(x - 15, y, 30, 18);
            c.fillStyle = canvas.ink; c.fillRect(x - 15, y, 30, 5);
            line(c, "#4cc9f0", 3, [x, y, x, y - 11]);
            if (t % 20 < 15) dot(c, x, y - 15 + Math.sin(t * 10), 3, "#ffbe0b");
            else say(c, "Yay!", x, y - 18, width * 0.3, canvas.ink);
        }

        function newyear(c, t) {
            fireworks(c, t);
            say(c, String(new Date().getFullYear()), width / 2, height * 0.5, width * 0.34, canvas.ink);
        }

        onPaint: {
            const c = getContext("2d");
            c.reset();
            const now = new Date();
            const past = now.getMinutes() * 60 + now.getSeconds() + now.getMilliseconds() / 1000;
            const sec = (Date.now() - root.started) / 1000 * root.slow;
            let list = root.preview ? [root.preview] : root.today;
            // Calm days play once, at the start of each hour
            if (!root.preview) list = list.filter(n => root.hourly.indexOf(n) < 0 || past * root.slow < root.cycle);
            if (!list.length) return;
            const name = list[Math.floor(sec / root.cycle) % list.length];
            const t = !root.preview && root.hourly.indexOf(name) >= 0 ? past * root.slow : sec % root.cycle;
            if (typeof canvas[name] === "function") canvas[name](c, t);
        }
    }

    onTodayChanged: { started = Date.now(); canvas.requestPaint(); }
    onDarkChanged: canvas.requestPaint()
    onPreviewChanged: { started = Date.now(); canvas.requestPaint(); }
}
