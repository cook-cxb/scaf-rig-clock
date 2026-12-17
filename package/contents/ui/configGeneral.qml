import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

KCM.SimpleKCM {
    property alias cfg_faceStyle: face.currentIndex
    property alias cfg_use24h: h24.checked
    property alias cfg_animate: anim.checked
    property alias cfg_heading: heading.text
    property alias cfg_solLabel: sol.text
    property alias cfg_latitude: lat.text
    property alias cfg_longitude: lon.text

    Kirigami.FormLayout {
        QQC2.ComboBox { id: face; Kirigami.FormData.label: "Style:"; model: ["Rectangular", "Round"] }
        QQC2.CheckBox { id: h24; text: "24-hour time" }
        QQC2.CheckBox { id: anim; text: "Animate pulse line" }
        QQC2.TextField { id: heading; Kirigami.FormData.label: "Heading:" }
        QQC2.TextField { id: sol; Kirigami.FormData.label: "Label:" }
        QQC2.TextField { id: lat; Kirigami.FormData.label: "Latitude:"; placeholderText: "24.86" }
        QQC2.TextField { id: lon; Kirigami.FormData.label: "Longitude:"; placeholderText: "67.01" }
        QQC2.Label { text: "Weather data by Open-Meteo.com. Leave empty to turn off." }
    }
}
