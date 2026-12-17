import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasma5support as P5Support
import org.kde.ksysguard.sensors as Sensors

PlasmoidItem {
    id: root
    preferredRepresentation: fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    property var now: new Date()
    property int battery: -1
    property real volts: 0
    property string batteryState: ""
    property string temperature: "--"
    property string atmos: "SET LOCATION"
    readonly property string place: Plasmoid.configuration.latitude.trim() + "," + Plasmoid.configuration.longitude.trim()

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    Sensors.Sensor { id: cpuSensor; sensorId: "cpu/all/usage"; updateRateLimit: 2000 }
    Sensors.Sensor { id: ramSensor; sensorId: "memory/physical/usedPercent"; updateRateLimit: 2000 }

    P5Support.DataSource {
        engine: "executable"
        interval: 30000
        connectedSources: ["d=$(ls -d /sys/class/power_supply/BAT* 2>/dev/null | head -n1); [ -n \"$d\" ] && echo \"$(cat $d/capacity) $(cat $d/voltage_now 2>/dev/null || echo 0) $(cat $d/status)\""]
        onNewData: (source, data) => {
            const p = (data.stdout || "").trim().split(" ")
            if (p.length < 3) { root.battery = -1; return }
            root.battery = Number(p[0])
            root.volts = Number(p[1]) / 1000000
            root.batteryState = p.slice(2).join(" ").toUpperCase()
        }
    }

    function describe(code) {
        if (code === 0) return "CLEAR"
        if (code <= 3) return "CLOUDY"
        if (code <= 48) return "FOG"
        if (code <= 67) return "RAIN"
        if (code <= 77) return "SNOW"
        if (code <= 82) return "SHOWERS"
        if (code <= 86) return "SNOW"
        return "STORM"
    }

    function fetchWeather() {
        const lat = Number(Plasmoid.configuration.latitude), lon = Number(Plasmoid.configuration.longitude)
        temperature = "--"
        if (!Plasmoid.configuration.latitude.trim() || !Plasmoid.configuration.longitude.trim() || isNaN(lat) || isNaN(lon)) {
            atmos = "SET LOCATION"
            return
        }
        atmos = "SYNCING"
        const requested = place
        const x = new XMLHttpRequest()
        x.onreadystatechange = () => {
            if (x.readyState !== XMLHttpRequest.DONE || requested !== root.place) return
            try {
                const c = JSON.parse(x.responseText).current
                root.temperature = Math.round(c.temperature_2m) + "°C"
                root.atmos = root.describe(c.weather_code)
            } catch (e) {
                root.atmos = "NO LINK"
            }
        }
        x.open("GET", "https://api.open-meteo.com/v1/forecast?latitude=" + lat + "&longitude=" + lon + "&current=temperature_2m,weather_code")
        x.send()
    }

    onPlaceChanged: fetchWeather()
    Component.onCompleted: fetchWeather()
    Timer { interval: 900000; running: true; repeat: true; onTriggered: root.fetchWeather() }

    fullRepresentation: ClockFace {
        Layout.minimumWidth: 300
        Layout.minimumHeight: round ? 300 : 170
        Layout.preferredWidth: round ? 460 : 640
        Layout.preferredHeight: round ? 460 : 345

        round: Plasmoid.configuration.faceStyle === 1
        now: root.now
        use24h: Plasmoid.configuration.use24h
        animate: Plasmoid.configuration.animate
        heading: Plasmoid.configuration.heading
        solLabel: Plasmoid.configuration.solLabel
        battery: root.battery
        volts: root.volts
        batteryState: root.batteryState
        cpu: Number(cpuSensor.value) || 0
        ram: Number(ramSensor.value) || 0
        temperature: root.temperature
        atmos: root.atmos
    }
}
