import QtQuick

// Pure QtQuick: draws the clock from the values it is given.
Item {
    id: face

    property bool round: false
    property var now: new Date()
    property bool use24h: false
    property bool animate: true
    property string heading: ""
    property string solLabel: ""
    property int battery: -1
    property real volts: 0
    property string batteryState: ""
    property real cpu: 0
    property real ram: 0
    property string temperature: "--"
    property string atmos: ""

    readonly property color glow: "#86eefa"
    readonly property color dim: "#6fb3c2"
    readonly property var en: Qt.locale("en_US")
    readonly property string timeText: {
        let h = now.getHours()
        if (!use24h) h = h % 12 || 12
        const two = n => (n < 10 ? "0" : "") + n
        return two(h) + ":" + two(now.getMinutes()) + ":" + two(now.getSeconds())
    }
    readonly property string dateText: en.toString(now, "ddd '//' dd MMM").toUpperCase()
    readonly property int meter: battery >= 0 ? battery : Math.round(ram)

    FontLoader { id: digits; source: "../fonts/DSEG7Classic-Bold.ttf" }

    component Label: Text {
        color: face.glow
        font.family: "sans-serif"
        font.bold: true
        font.pixelSize: 19
        elide: Text.ElideRight
    }

    component Time: Item {
        property int size: 120
        width: ghost.width
        height: ghost.height
        Text {
            id: ghost
            text: "88:88:88"
            color: face.glow
            opacity: 0.08
            font.family: digits.name
            font.pixelSize: parent.size
        }
        Text { text: face.timeText; color: face.glow; font: ghost.font }
    }

    component Power: Column {
        spacing: 7
        Label { text: (face.battery >= 0 ? "PWR: " : "RAM: ") + face.meter + "%" }
        Row {
            spacing: 3
            Repeater {
                model: 10
                Rectangle {
                    width: 14; height: 24; color: face.glow
                    opacity: index < Math.round(face.meter / 10) ? 1 : 0.15
                }
            }
        }
        Label {
            width: 190
            color: face.dim
            font.pixelSize: 15
            text: face.battery >= 0 ? (face.volts > 0 ? face.volts.toFixed(2) + "V  " : "") + face.batteryState : "MEMORY IN USE"
        }
    }

    component Weather: Column {
        spacing: 4
        Label { text: "EXT TEMP: " + face.temperature }
        Label { text: "ATMOS:"; color: face.dim; font.pixelSize: 15 }
        Label { text: face.atmos; width: 190 }
    }

    component Pulse: Item {
        id: pulse
        property real offset: 0
        Canvas {
            id: canvas
            anchors.fill: parent
            onPaint: {
                const g = getContext("2d")
                g.reset()
                const mid = height * 0.65
                const amp = height * (0.2 + 0.4 * Math.min(face.cpu, 100) / 100)
                const beat = 110
                const shape = [[0,0],[30,0],[38,-0.2],[46,0],[54,0.3],[61,-1],[68,0.5],[75,0],[90,-0.25],[100,0],[110,0]]
                g.strokeStyle = face.glow
                g.lineWidth = 2.5
                g.beginPath()
                g.moveTo(-pulse.offset, mid)
                for (let x = -pulse.offset; x < width; x += beat)
                    for (const p of shape) g.lineTo(x + p[0], mid + p[1] * amp)
                g.stroke()
            }
        }
        Label { anchors.right: parent.right; text: "CPU " + Math.round(face.cpu) + "%"; font.pixelSize: 13; color: face.dim }
        Timer {
            interval: 66
            repeat: true
            running: face.animate && face.visible
            onTriggered: { pulse.offset = (pulse.offset + 2 + face.cpu / 20) % 110; canvas.requestPaint() }
        }
        Connections { target: face; function onCpuChanged() { canvas.requestPaint() } }
    }

    Item {
        id: stage
        width: face.round ? 970 : 1092
        height: face.round ? 971 : 589
        anchors.centerIn: parent
        scale: Math.min(face.width / width, face.height / height)

        // Rectangular screen, behind the frame
        Item {
            anchors.fill: parent
            visible: !face.round
            Rectangle { x: 118; y: 125; width: 856; height: 341; radius: 18; color: "#0c222b" }

            Label { x: 160; y: 148; width: 520; text: face.heading + " // TACTICAL TELEMETRY"; color: face.dim }
            Label { x: 700; y: 148; width: 232; horizontalAlignment: Text.AlignRight; text: "[ SYNC: ACTIVE ]" }

            Time { id: rectTime; x: (stage.width - width) / 2 - 16; y: 180; size: 118 }
            Label { anchors.left: rectTime.right; anchors.leftMargin: 8; y: 180; visible: !face.use24h; text: face.now.getHours() < 12 ? "AM" : "PM"; font.pixelSize: 26 }

            Rectangle { x: 150; y: 310; width: 792; height: 1; color: face.dim; opacity: 0.5 }
            Label { x: 160; y: 315; width: 772; horizontalAlignment: Text.AlignHCenter; text: face.dateText + "     " + face.solLabel; font.pixelSize: 24 }

            Power { x: 165; y: 354 }
            Pulse { x: 390; y: 352; width: 320; height: 84; visible: !face.round }
            Weather { x: 735; y: 354 }
        }

        // Round screen
        Item {
            anchors.fill: parent
            visible: face.round
            Rectangle { x: 135; y: 135; width: 700; height: 700; radius: 350; color: "#0c222b" }

            Label { x: 265; y: 205; width: 440; horizontalAlignment: Text.AlignHCenter; text: face.heading; font.pixelSize: 34 }
            Label { x: 265; y: 250; width: 440; horizontalAlignment: Text.AlignHCenter; text: "SYSTEM SYNC // ACTIVE"; color: face.dim }

            Time { id: roundTime; x: (stage.width - width) / 2; y: 325; size: 100 }
            Label { anchors.right: roundTime.right; y: 295; visible: !face.use24h; text: face.now.getHours() < 12 ? "AM" : "PM"; font.pixelSize: 24 }

            Label { x: 235; y: 445; width: 500; horizontalAlignment: Text.AlignHCenter; text: face.dateText; font.pixelSize: 36 }
            Label { x: 235; y: 492; width: 500; horizontalAlignment: Text.AlignHCenter; text: face.solLabel; color: face.dim; font.pixelSize: 24 }

            Power { x: 235; y: 545 }
            Weather { x: 560; y: 545 }
            Pulse { x: 290; y: 660; width: 390; height: 100; visible: face.round }
        }

        Image {
            anchors.fill: parent
            source: face.round ? "../images/frame-round.png" : "../images/frame-rect.png"
            mipmap: true
        }
    }
}
