pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.plasma.components as PlasmaComponents

Item {
    id: root

    enum LayoutMode {
        Automatic,
        Horizontal,
        Vertical
    }

    property bool verticalPanel: false
    property int layoutMode: TrafficReadout.Automatic
    property bool uploadFirst: false
    property string downloadText
    property string uploadText
    property RateFormat rateFormat: RateFormat {}
    property int characterSet: 0
    property string downloadCharacter: "↓"
    property string uploadCharacter: "↑"
    property bool showDownloadIcon: true
    property bool showUploadIcon: true
    property bool useCustomFont: false
    property font customFont
    property int fontSize: 0
    property int iconSpacing: 4
    property int readingSpacing: 8
    property int rateTextWidth: 0

    readonly property var characterSets: [
        ["↓", "↑"], ["⬇", "⬆"], ["⇩", "⇧"], ["⇓", "⇑"],
        ["↡", "↟"], ["⇣", "⇡"], ["▾", "▴"], ["▼", "▲"],
        ["▽", "△"], ["⤓", "⤒"], ["⮟", "⮝"], ["⮮", "⮭"],
        ["🢗", "🢕"], ["⮋", "⮉"], ["⌄", "⌃"]
    ]
    readonly property var characters: characterSet === characterSets.length
        ? [downloadCharacter, uploadCharacter] : (characterSets[characterSet] ?? characterSets[0])
    readonly property bool stacked: layoutMode === TrafficReadout.Vertical
        || (layoutMode === TrafficReadout.Automatic && verticalPanel)
    readonly property font displayFont: fontMetrics.font
    readonly property int automaticFontSize: Math.max(1, Math.round(fontMetrics.systemFont.pointSize > 0
        ? fontMetrics.systemFont.pointSize : fontMetrics.systemFont.pixelSize * 72 / (Screen.logicalPixelDensity * 25.4)))

    readonly property int automaticRateWidth: Math.ceil(rateFormat.maximumLength(displayFont, fontMetrics)) + 2
    readonly property int rateWidth: rateTextWidth > 0 ? rateTextWidth : automaticRateWidth

    implicitWidth: readings.implicitWidth
    implicitHeight: readings.implicitHeight

    FontMetrics {
        id: fontMetrics

        readonly property font systemFont: {
            const themeFont = root.Kirigami.Theme.fixedWidthFont;
            return themeFont && themeFont.family ? themeFont : Qt.font({ family: "monospace" });
        }
        readonly property font sourceFont: root.useCustomFont ? root.customFont : systemFont
        readonly property real requestedPointSize: root.fontSize || systemFont.pointSize
        readonly property int requestedPixelSize: systemFont.pixelSize

        // Copy the whole font before resizing so Qt keeps the system font's fallback hints.
        function updateFont(): void {
            font = sourceFont;
            if (requestedPointSize > 0) {
                if (font.pointSize !== requestedPointSize) {
                    font.pointSize = requestedPointSize;
                }
            } else if (requestedPixelSize > 0 && font.pixelSize !== requestedPixelSize) {
                font.pixelSize = requestedPixelSize;
            }
        }

        onSourceFontChanged: updateFont()
        onRequestedPointSizeChanged: updateFont()
        onRequestedPixelSizeChanged: updateFont()
        Component.onCompleted: updateFont()
    }

    GridLayout {
        id: readings
        objectName: "readings"
        anchors.centerIn: parent
        columns: root.stacked ? 1 : 2
        columnSpacing: root.readingSpacing
        rowSpacing: root.readingSpacing
        scale: Math.min(1, root.width / Math.max(1, width), root.height / Math.max(1, height))

        Repeater {
            model: 2

            delegate: RowLayout {
                id: reading

                required property int index
                readonly property bool isUpload: root.uploadFirst ? index === 0 : index === 1
                readonly property string rate: isUpload ? root.uploadText : root.downloadText

                objectName: isUpload ? "uploadReading" : "downloadReading"
                spacing: root.iconSpacing
                Layout.alignment: Qt.AlignLeft | Qt.AlignVCenter

                PlasmaComponents.Label {
                    objectName: "directionCharacter"
                    visible: text.length > 0 && (reading.isUpload ? root.showUploadIcon : root.showDownloadIcon)
                    text: root.characters[reading.isUpload ? 1 : 0]
                    font: root.displayFont
                    textFormat: Text.PlainText
                    Accessible.ignored: true
                }

                PlasmaComponents.Label {
                    // Let the layout use the label's implicit width in dynamic mode.
                    Layout.preferredWidth: root.rateTextWidth < 0 ? -1 : root.rateWidth
                    text: reading.rate
                    font: root.displayFont
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    Accessible.name: (reading.isUpload ? qsTr("Upload speed: %1") : qsTr("Download speed: %1")).arg(text)
                }
            }
        }
    }
}
