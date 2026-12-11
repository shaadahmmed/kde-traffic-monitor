import QtQuick
import org.kde.ksysguard.formatter as KSysGuard

QtObject {
    enum UnitMode {
        AutomaticBytes,
        AutomaticBits,
        Bytes,
        Kibibytes,
        Mebibytes,
        Gibibytes,
        Bits,
        Kilobits,
        Megabits,
        Gigabits
    }

    property int unitMode: RateFormat.AutomaticBytes
    property bool showPerSecond: true
    property int perSecondStyle: 0

    readonly property var unitChoices: [
        qsTr("Automatic (bytes)"), qsTr("Automatic (bits)"),
        "B", "KiB", "MiB", "GiB", "b", "kb", "Mb", "Gb",
    ]
    readonly property var perSecondSuffixes: ["/s", "ps", "/sec", "\u202f" + qsTr("per second"), "\u202fs⁻¹"]
    readonly property string unavailableText: qsTr("—", "Unavailable network speed")
    readonly property string perSecondSuffix: showPerSecond ? (perSecondSuffixes[perSecondStyle] ?? perSecondSuffixes[0]) : ""

    function format(bytesPerSecond: real): string {
        if (!Number.isFinite(bytesPerSecond) || bytesPerSecond < 0) {
            return unavailableText;
        }
        if (unitMode <= RateFormat.AutomaticBytes || unitMode >= unitChoices.length) {
            const useDefaultSuffix = perSecondSuffix === "/s";
            const unit = useDefaultSuffix ? KSysGuard.Units.UnitByteRate : KSysGuard.Units.UnitByte;
            const text = KSysGuard.Formatter.formatValueShowNull(bytesPerSecond, unit);
            return useDefaultSuffix ? text : text + perSecondSuffix;
        }

        const bits = unitMode === RateFormat.AutomaticBits || unitMode >= RateFormat.Bits;
        const base = bits ? 1000 : 1024;
        let amount = bits ? bytesPerSecond * 8 : bytesPerSecond;
        let prefix = unitMode - (bits ? RateFormat.Bits : RateFormat.Bytes);
        let symbol = unitChoices[unitMode];
        if (unitMode === RateFormat.AutomaticBits) {
            const symbols = ["b", "kb", "Mb", "Gb", "Tb", "Pb"];
            prefix = 0;
            // Promote values that would round up to 1000 in the current unit.
            while (prefix < symbols.length - 1 && amount >= base - (prefix === 0 ? 0.5 : 0.05)) {
                amount /= base;
                prefix++;
            }
            symbol = symbols[prefix];
        } else {
            amount /= Math.pow(base, prefix);
        }
        const number = amount.toLocaleString(Qt.locale(), "f", prefix === 0 ? 0 : 1);
        return qsTr("%1 %2", "Speed amount and unit symbol").arg(number).arg(symbol) + perSecondSuffix;
    }

    function maximumLength(font: font, metrics: FontMetrics): real {
        if (unitMode <= RateFormat.AutomaticBytes || unitMode >= unitChoices.length) {
            if (perSecondSuffix === "/s") {
                return KSysGuard.Formatter.maximumLength(KSysGuard.Units.UnitByteRate, font);
            }
            return KSysGuard.Formatter.maximumLength(KSysGuard.Units.UnitByte, font)
                + metrics.advanceWidth(perSecondSuffix);
        }
        // Reserve room for up to 1 Tb/s when the unit is fixed.
        const sample = unitMode === RateFormat.AutomaticBits ? 999.9e6 / 8 : 1e12 / 8;
        return metrics.advanceWidth(format(sample));
    }
}
