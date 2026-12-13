import QtQuick
import QtTest
import org.kde.kirigami as Kirigami
import "../package/contents/ui"

TestCase {
    id: testCase

    name: "TrafficReadout"
    when: windowShown
    width: 320
    height: 240

    Component {
        id: readoutComponent

        TrafficReadout {
            downloadText: "0 B/s"
            uploadText: "0 B/s"
        }
    }

    function test_panelLayoutAndOrder() {
        const readout = createTemporaryObject(readoutComponent, testCase);
        const download = findChild(readout, "downloadReading");
        const upload = findChild(readout, "uploadReading");

        tryVerify(() => download.x < upload.x);
        compare(download.y, upload.y);

        readout.verticalPanel = true;
        tryVerify(() => download.y < upload.y);
        compare(download.x, upload.x);

        readout.uploadFirst = true;
        compare(findChild(readout, "uploadReading"), download);
        compare(findChild(readout, "downloadReading"), upload);

        readout.layoutMode = TrafficReadout.Horizontal;
        tryVerify(() => download.x < upload.x);
        compare(download.y, upload.y);

        readout.verticalPanel = false;
        readout.layoutMode = TrafficReadout.Vertical;
        tryVerify(() => download.y < upload.y);
    }

    function test_rateUpdatesKeepWidth() {
        const readout = createTemporaryObject(readoutComponent, testCase);
        tryVerify(() => readout.implicitWidth > 0);
        const width = readout.implicitWidth;

        readout.downloadText = "999.9 MiB/s";
        readout.uploadText = "1.2 GiB/s";
        waitForRendering(readout);
        compare(readout.implicitWidth, width);

        readout.iconSpacing += 5;
        readout.readingSpacing += 6;
        tryCompare(readout, "implicitWidth", width + 16);
    }

    function test_configurableRateTextWidth() {
        const readout = createTemporaryObject(readoutComponent, testCase, {
            showDownloadIcon: false,
            showUploadIcon: false,
            readingSpacing: 0,
        });
        const download = findChild(readout, "downloadReading");
        const upload = findChild(readout, "uploadReading");
        const automaticWidth = readout.rateWidth;
        tryCompare(readout, "implicitWidth", automaticWidth * 2);

        readout.rateTextWidth = 28;
        tryCompare(readout, "implicitWidth", 56);
        compare(download.width, 28);
        compare(upload.width, 28);

        readout.downloadText = "999.9 MiB/s";
        waitForRendering(readout);
        compare(download.width, 28);

        readout.rateTextWidth = 0;
        tryCompare(readout, "implicitWidth", automaticWidth * 2);
    }

    function test_dynamicRateTextWidth_data() {
        return [
            { tag: "horizontal panel", verticalPanel: false },
            { tag: "vertical panel", verticalPanel: true },
        ];
    }

    function test_dynamicRateTextWidth(data) {
        const readout = createTemporaryObject(readoutComponent, testCase, {
            verticalPanel: data.verticalPanel,
            showDownloadIcon: false,
            showUploadIcon: false,
            rateTextWidth: -1,
        });
        const upload = findChild(readout, "uploadReading");
        tryVerify(() => upload.implicitWidth > 0 && readout.implicitWidth > 0);
        const shortWidth = readout.implicitWidth;
        const uploadWidth = upload.implicitWidth;

        readout.downloadText = "999.9 MiB/s";
        tryVerify(() => readout.implicitWidth > shortWidth);
        compare(upload.implicitWidth, uploadWidth);

        readout.downloadText = readout.rateFormat.unavailableText;
        tryVerify(() => readout.implicitWidth <= shortWidth);
        readout.downloadText = "0 B/s";
        tryCompare(readout, "implicitWidth", shortWidth);
    }

    function test_characterPresetsAndCustom() {
        const readout = createTemporaryObject(readoutComponent, testCase);
        const download = findChild(findChild(readout, "downloadReading"), "directionCharacter");
        const uploadRow = findChild(readout, "uploadReading");
        const upload = findChild(uploadRow, "directionCharacter");
        compare(readout.characterSets.length, 15);
        compare(download.text, "↓");
        compare(upload.text, "↑");

        readout.characterSet = 7;
        compare(download.text, "▼");
        compare(upload.text, "▲");

        readout.characterSet = 14;
        compare(download.text, "⌄");
        compare(upload.text, "⌃");

        readout.characterSet = 15;
        readout.downloadCharacter = "D";
        readout.uploadCharacter = "U";
        compare(download.text, "D");
        compare(upload.text, "U");

        tryVerify(() => uploadRow.implicitWidth > readout.rateWidth);
        readout.showUploadIcon = false;
        tryCompare(uploadRow, "implicitWidth", readout.rateWidth);
    }

    function test_unitsAndPerSecond() {
        const readout = createTemporaryObject(readoutComponent, testCase);
        const format = readout.rateFormat;
        const locale = Qt.locale();
        const one = (1).toLocaleString(locale, "f", 1);
        const bytes = (125).toLocaleString(locale, "f", 0);
        const defaultWidth = readout.automaticRateWidth;

        format.unitMode = RateFormat.AutomaticBits;
        compare(format.format(125), one + " kb/s");
        format.unitMode = RateFormat.Mebibytes;
        compare(format.format(1048576), one + " MiB/s");
        format.unitMode = RateFormat.Megabits;
        compare(format.format(125000), one + " Mb/s");
        format.unitMode = RateFormat.Bytes;
        const shortWidth = readout.automaticRateWidth;
        verify(shortWidth > defaultWidth);

        format.perSecondStyle = 1;
        compare(format.format(125), bytes + " Bps");
        format.perSecondStyle = 2;
        compare(format.format(125), bytes + " B/sec");
        format.perSecondStyle = 3;
        compare(format.format(125), bytes + " B\u202fper second");
        verify(readout.automaticRateWidth > shortWidth);
        format.perSecondStyle = 4;
        compare(format.format(125), bytes + " B\u202fs⁻¹");
        format.showPerSecond = false;
        compare(format.format(125), bytes + " B");
        compare(format.format(NaN), format.unavailableText);
        compare(format.format(-1), format.unavailableText);
    }

    function test_automaticBitsPromotesRoundedValues() {
        const readout = createTemporaryObject(readoutComponent, testCase);
        const format = readout.rateFormat;
        const locale = Qt.locale();
        format.unitMode = RateFormat.AutomaticBits;

        compare(format.format(999 / 8), (999).toLocaleString(locale, "f", 0) + " b/s");
        compare(format.format(999.5 / 8), (1).toLocaleString(locale, "f", 1) + " kb/s");
        compare(format.format(999940 / 8), (999.9).toLocaleString(locale, "f", 1) + " kb/s");
        compare(format.format(999950 / 8), (1).toLocaleString(locale, "f", 1) + " Mb/s");
    }

    function test_largeFontFitsThinPanel() {
        const readout = createTemporaryObject(readoutComponent, testCase, {
            width: 36,
            height: 80,
            verticalPanel: true,
            fontSize: 24,
        });
        const readings = findChild(readout, "readings");

        compare(readout.displayFont.pointSize, 24);
        tryVerify(() => readings.scale > 0 && readings.scale < 1);
        verify(readings.width * readings.scale <= readout.width + 0.01);
        verify(readings.height * readings.scale <= readout.height + 0.01);
    }

    function test_fontSizeOverrideAndReset() {
        const readout = createTemporaryObject(readoutComponent, testCase);
        const systemFont = readout.Kirigami.Theme.fixedWidthFont;
        const customFont = Qt.font({ family: "serif", letterSpacing: 2, pointSize: 18 });
        const download = findChild(readout, "downloadReading");
        const label = download.children.find(child => child.text === readout.downloadText);

        compare(label.font.family, systemFont.family);

        readout.customFont = customFont;
        readout.useCustomFont = true;
        readout.fontSize = 24;
        compare(label.font.family, customFont.family);
        compare(label.font.letterSpacing, customFont.letterSpacing);
        compare(label.font.pointSize, 24);
        compare(readout.customFont.pointSize, 18);

        readout.useCustomFont = false;
        compare(label.font.family, systemFont.family);
        compare(label.font.pointSize, 24);
        compare(readout.Kirigami.Theme.fixedWidthFont.pointSize, systemFont.pointSize);

        readout.fontSize = 0;
        compare(readout.displayFont, systemFont);
    }
}
