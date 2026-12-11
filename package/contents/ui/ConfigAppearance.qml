pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid

KCM.SimpleKCM {
    id: page

    property bool cfg_useCustomFont
    property font cfg_customFont
    property alias cfg_fontSize: fontSize.configuredValue
    property alias cfg_characterSet: characterSet.currentIndex
    property alias cfg_downloadCharacter: downloadCharacter.text
    property alias cfg_uploadCharacter: uploadCharacter.text
    property alias cfg_showDownloadIcon: showDownloadCharacter.checked
    property alias cfg_showUploadIcon: showUploadCharacter.checked
    property alias cfg_iconSpacing: iconSpacing.value
    property alias cfg_readingSpacing: readingSpacing.value
    property alias cfg_rateTextWidth: rateTextWidth.configuredValue
    property alias cfg_layoutMode: layoutMode.currentIndex
    property bool cfg_uploadFirst
    property alias cfg_unitMode: unitMode.currentIndex
    property alias cfg_showPerSecond: showPerSecond.checked
    property alias cfg_perSecondStyle: perSecondStyle.currentIndex
    property alias cfg_updateInterval: updateInterval.value

    FontDialog {
        id: fontDialog

        property real originalPointSize

        title: i18n("Choose a font")
        onAccepted: {
            page.cfg_customFont = selectedFont;
            page.cfg_useCustomFont = true;
            if (selectedFont.pointSize > 0 && selectedFont.pointSize !== originalPointSize) {
                page.cfg_fontSize = Math.round(selectedFont.pointSize);
            }
        }
    }

    Kirigami.FormLayout {
        Layout.fillWidth: true

        RowLayout {
            Kirigami.FormData.label: i18n("Font:")
            Kirigami.FormData.buddyFor: chooseFont

            Controls.Button {
                id: chooseFont

                text: page.cfg_useCustomFont ? page.cfg_customFont.family : i18n("System monospace")
                Accessible.name: i18n("Choose font, current font is %1", text)
                onClicked: {
                    fontDialog.originalPointSize = preview.displayFont.pointSize;
                    fontDialog.selectedFont = preview.displayFont;
                    fontDialog.open();
                }
            }

            Controls.Button {
                text: i18n("Reset font")
                enabled: page.cfg_useCustomFont
                onClicked: page.cfg_useCustomFont = false
            }
        }

        DefaultSpinBox {
            id: fontSize

            Kirigami.FormData.label: i18n("Font size (pt):")
            maximum: 72
            automaticValue: preview.automaticFontSize
        }

        Controls.ComboBox {
            id: characterSet

            Kirigami.FormData.label: i18n("Characters (download / upload):")
            model: preview.characterSets.map(pair => i18nc("Download and upload character pair", "%1 / %2", pair[0], pair[1]))
                .concat(i18n("Custom"))
        }

        Controls.TextField {
            id: downloadCharacter

            Kirigami.FormData.label: i18n("Download character:")
            visible: page.cfg_characterSet === preview.characterSets.length
        }

        Controls.TextField {
            id: uploadCharacter

            Kirigami.FormData.label: i18n("Upload character:")
            visible: page.cfg_characterSet === preview.characterSets.length
        }

        Controls.CheckBox {
            id: showDownloadCharacter
            text: i18n("Show download character")
        }

        Controls.CheckBox {
            id: showUploadCharacter
            text: i18n("Show upload character")
        }

        Controls.SpinBox {
            id: iconSpacing

            Kirigami.FormData.label: i18n("Character spacing (px):")
            from: 0
            to: 64
            editable: true
        }

        Controls.SpinBox {
            id: readingSpacing

            Kirigami.FormData.label: i18n("Reading spacing (px):")
            from: 0
            to: 64
            editable: true
        }

        DefaultSpinBox {
            id: rateTextWidth

            Kirigami.FormData.label: i18n("Speed text width (px):")
            maximum: 1024
            automaticValue: preview.automaticRateWidth
        }

        Controls.ComboBox {
            id: unitMode

            Kirigami.FormData.label: i18n("Speed units:")
            model: preview.rateFormat.unitChoices
        }

        Controls.CheckBox {
            id: showPerSecond
            text: i18n("Show per second")
        }

        Controls.ComboBox {
            id: perSecondStyle

            Kirigami.FormData.label: i18n("Per-second style:")
            model: preview.rateFormat.perSecondSuffixes.map(suffix => suffix.trim())
            enabled: page.cfg_showPerSecond
        }

        Controls.ComboBox {
            id: layoutMode

            Kirigami.FormData.label: i18n("Layout:")
            model: [i18n("Automatic"), i18n("Horizontal"), i18n("Vertical")]
        }

        Controls.ComboBox {
            Kirigami.FormData.label: i18n("Reading order:")
            model: [i18n("Download first"), i18n("Upload first")]
            currentIndex: page.cfg_uploadFirst ? 1 : 0
            onActivated: index => page.cfg_uploadFirst = index === 1
        }

        Controls.SpinBox {
            id: updateInterval

            Kirigami.FormData.label: i18n("Update interval (seconds):")
            from: 1
            to: 60
            editable: true
        }

        Controls.Frame {
            Kirigami.FormData.label: i18n("Preview:")
            Layout.fillWidth: true

            contentItem: TrafficReadout {
                id: preview

                verticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
                downloadText: rateFormat.format(2516582)
                uploadText: rateFormat.format(184320)
                rateFormat: RateFormat {
                    unitMode: page.cfg_unitMode
                    showPerSecond: page.cfg_showPerSecond
                    perSecondStyle: page.cfg_perSecondStyle
                }
                characterSet: page.cfg_characterSet
                downloadCharacter: page.cfg_downloadCharacter
                uploadCharacter: page.cfg_uploadCharacter
                showDownloadIcon: page.cfg_showDownloadIcon
                showUploadIcon: page.cfg_showUploadIcon
                useCustomFont: page.cfg_useCustomFont
                customFont: page.cfg_customFont
                fontSize: page.cfg_fontSize
                iconSpacing: page.cfg_iconSpacing
                readingSpacing: page.cfg_readingSpacing
                rateTextWidth: page.cfg_rateTextWidth
                layoutMode: page.cfg_layoutMode
                uploadFirst: page.cfg_uploadFirst
            }
        }
    }

    component DefaultSpinBox: RowLayout {
        id: setting

        required property int automaticValue
        required property int maximum
        property int configuredValue: 0

        Kirigami.FormData.buddyFor: spinBox

        Controls.SpinBox {
            id: spinBox

            from: 1
            to: Math.max(setting.maximum, setting.automaticValue)
            editable: true
            value: setting.configuredValue || setting.automaticValue
            onValueModified: setting.configuredValue = value
        }

        Controls.Button {
            enabled: setting.configuredValue !== 0
            text: i18n("Reset")
            onClicked: setting.configuredValue = 0
        }
    }
}
