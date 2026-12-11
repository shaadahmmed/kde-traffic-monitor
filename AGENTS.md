# Traffic Monitor

Traffic Monitor is a KDE Plasma 6 QML applet. KDE installs the files in `package/` directly.

- **Sensors.** `package/contents/ui/main.qml` reads aggregate upload and download rates from KDE System Monitor in bytes per second. Preserve the difference between an unavailable reading and a real zero. Keep the tooltip and panel text on the same formatting path.
- **Readout.** `TrafficReadout.qml` is shared by the panel and the `ConfigAppearance.qml` preview. Rate changes should preserve the readout's width. Keep unit conversion and reserved width calculation together in `RateFormat.qml`.
- **Settings.** Keep KConfig entries in `package/contents/config/main.xml` aligned with the `cfg_*` properties in `ConfigAppearance.qml` and the applet's bindings. Persisted choices are integer indices. Preserve existing meanings and verify ranges when changing a list of presets, units, or suffixes.
- **Package.** Keep the package ID in `package/metadata.json` stable so upgrades find existing installations. Start with the [README](README.md) for installation and upgrade commands.
- **Verification.** Follow [CONTRIBUTING.md](CONTRIBUTING.md) for the Qt 6 test command and manual checks. Use `tests/tst_TrafficReadout.qml` for reproducible formatting and layout regressions. Report which Plasma checks ran.
