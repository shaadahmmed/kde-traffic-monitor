# Traffic Monitor

<img src="assets/traffic-monitor-logo.png" alt="Traffic Monitor logo" width="64" height="64" align="right">

Traffic Monitor is a KDE Plasma 6 panel widget that shows live download and upload speeds. It reads Plasma's system monitor sensors for aggregate network activity.

- Fits horizontal and vertical panels with automatic, dynamic, or fixed-pixel speed text widths. The default keeps the width steady as speeds change.
- Supports automatic or fixed byte and bit units, custom direction characters, and configurable fonts and spacing.
- Lets you choose the reading order and refresh interval, with a live preview in the appearance settings.

![Traffic Monitor showing sample speeds in horizontal and vertical layouts](assets/traffic-monitor-preview.png)

[View the widget on a Plasma desktop](assets/traffic-monitor-plasma.png)

## Install

Traffic Monitor requires KDE Plasma 6 and the KDE System Monitor sensor library (`libksysguard`).

### KDE Store

Open **Add Widgets → Get New Widgets** in Plasma, search for **Traffic Monitor**, and install it. [Traffic Monitor on KDE Store](https://store.kde.org/p/2383974/)

### Manual install

Download the `.plasmoid` file and select **Install Widget From Local File** in Plasma's widget browser. [KDE Store](https://store.kde.org/p/2383974/), [GitHub Releases](https://github.com/shaadahmmed/kde-traffic-monitor/releases)

To install from a source checkout, run this command from the repository root.

```sh
kpackagetool6 --type Plasma/Applet --install ./package
```

Right-click a Plasma panel, enter edit mode, open **Add Widgets**, and add **Traffic Monitor**. Right-click the widget and choose **Configure Traffic Monitor** to change its appearance. An em dash means the sensor reading is unavailable. A zero means the sensor reported no traffic.

## Update or remove

For a Store installation, check **Get New Widgets** for updates. For a source installation, run the upgrade command after updating your checkout.

```sh
kpackagetool6 --type Plasma/Applet --upgrade ./package
```

To uninstall, remove the widget from the panel, then remove its package.

```sh
kpackagetool6 --type Plasma/Applet --remove io.github.trafficmonitor
```

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md) for testing and submitting changes and [RELEASING.md](RELEASING.md) for publishing updates.

## License

Traffic Monitor is available under the [MIT License](LICENSE).
