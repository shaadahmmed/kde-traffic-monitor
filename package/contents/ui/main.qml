pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

PlasmoidItem {
    id: root

    readonly property bool horizontalPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    readonly property bool verticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    property real downloadRate: NaN
    property real uploadRate: NaN
    readonly property string downloadText: panelRateFormat.format(downloadRate)
    readonly property string uploadText: panelRateFormat.format(uploadRate)

    function sensorRate(sensor: Sensors.Sensor): real {
        const rate = sensor.value;
        return sensor.status === Sensors.Sensor.Ready && Number.isFinite(rate) && rate >= 0 ? rate : NaN;
    }

    toolTipMainText: i18n("Traffic Monitor")
    toolTipTextFormat: Text.PlainText
    toolTipSubText: Plasmoid.configuration.uploadFirst ? i18n("Upload: %1\nDownload: %2", uploadText, downloadText)
        : i18n("Download: %1\nUpload: %2", downloadText, uploadText)

    preferredRepresentation: fullRepresentation

    RateFormat {
        id: panelRateFormat

        unitMode: root.Plasmoid.configuration.unitMode
        showPerSecond: root.Plasmoid.configuration.showPerSecond
        perSecondStyle: root.Plasmoid.configuration.perSecondStyle
    }

    Sensors.Sensor {
        id: downloadSensor
        sensorId: "network/all/download"
    }

    Sensors.Sensor {
        id: uploadSensor
        sensorId: "network/all/upload"
    }

    Timer {
        id: refreshTimer

        property bool hasReadings: false

        // Check for the first readings promptly, then refresh both on the configured schedule.
        interval: hasReadings ? (root.Plasmoid.configuration.updateInterval || 1) * 1000 : 1000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: {
            root.downloadRate = root.sensorRate(downloadSensor);
            root.uploadRate = root.sensorRate(uploadSensor);
            if (Number.isFinite(root.downloadRate) || Number.isFinite(root.uploadRate)) {
                refreshTimer.hasReadings = true;
            }
        }
    }

    fullRepresentation: TrafficReadout {
        verticalPanel: root.verticalPanel
        downloadText: root.downloadText
        uploadText: root.uploadText
        rateFormat: panelRateFormat
        characterSet: Plasmoid.configuration.characterSet
        downloadCharacter: Plasmoid.configuration.downloadCharacter
        uploadCharacter: Plasmoid.configuration.uploadCharacter
        showDownloadIcon: Plasmoid.configuration.showDownloadIcon
        showUploadIcon: Plasmoid.configuration.showUploadIcon
        useCustomFont: Plasmoid.configuration.useCustomFont
        customFont: Plasmoid.configuration.customFont
        fontSize: Plasmoid.configuration.fontSize
        iconSpacing: Plasmoid.configuration.iconSpacing
        readingSpacing: Plasmoid.configuration.readingSpacing
        rateTextWidth: Plasmoid.configuration.rateTextWidth
        layoutMode: Plasmoid.configuration.layoutMode
        uploadFirst: Plasmoid.configuration.uploadFirst

        // Panel thickness determines how much room the scaled readout needs along the panel.
        Layout.preferredWidth: root.horizontalPanel && height > 0
            ? Math.ceil(implicitWidth * Math.min(1, height / Math.max(1, implicitHeight))) : implicitWidth
        Layout.preferredHeight: root.verticalPanel && width > 0
            ? Math.ceil(implicitHeight * Math.min(1, width / Math.max(1, implicitWidth))) : implicitHeight
    }
}
