# Traffic Monitor

Traffic Monitor is a KDE Plasma 6 panel widget that shows live download and upload speeds. It reads Plasma's system monitor sensors for aggregate network activity.

- Fits horizontal and vertical panels and keeps the readout width steady as speeds change.
- Supports automatic or fixed byte and bit units, custom direction characters, and configurable fonts and spacing.
- Lets you choose the reading order and refresh interval, with a live preview in the appearance settings.

## Install

Use a Linux system running KDE Plasma 6 with its matching Qt 6 runtime and the KDE System Monitor sensor library (`libksysguard`). The widget installs directly from QML source.

From the repository root, install it for your user account.

```sh
kpackagetool6 --type Plasma/Applet --install ./package
```

Right-click a Plasma panel, enter edit mode, open **Add Widgets**, and add **Traffic Monitor**. Right-click the widget and choose **Configure Traffic Monitor** to change its appearance. An em dash means Plasma has yet to provide a valid reading for that direction. A zero shows a valid reading with no traffic.

## Update or remove

Run the upgrade command from the repository root after updating your checkout.

```sh
kpackagetool6 --type Plasma/Applet --upgrade ./package
```

To uninstall, remove the widget from the panel, then remove its package.

```sh
kpackagetool6 --type Plasma/Applet --remove io.github.trafficmonitor
```

## Contribute

See [CONTRIBUTING.md](CONTRIBUTING.md) for testing and submitting changes.

## License

Traffic Monitor is available under the [MIT License](LICENSE).
