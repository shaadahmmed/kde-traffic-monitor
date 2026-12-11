# Contributing

## Report an issue

Use the issue templates for bug reports and feature requests. For a bug, include your Linux distribution and Plasma and Qt versions, the panel orientation, relevant settings, and steps to reproduce it.

## Test changes

GitHub Actions runs the QML suite on pull requests, pushes to `main`, and release tags. To run it locally, use the Qt 6 QML test runner with the KDE QML modules the widget uses.

```sh
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests -o -,txt
```

Use your distribution's Qt 6 binary directory if the path differs. Systems with Qt 5 installed may resolve a bare `qmltestrunner` command to Qt 5.

To run a single test, add its name to the command.

```sh
QT_QPA_PLATFORM=offscreen /usr/lib/qt6/bin/qmltestrunner -input tests -o -,txt TrafficReadout::test_panelLayoutAndOrder
```

For a manual check, install or upgrade the widget using the [README](README.md). Open the applet in its own window with `plasmawindowed` in a Plasma session.

```sh
plasmawindowed io.github.trafficmonitor
```

For changes to layout or settings, also try the widget on horizontal and vertical panels. Check the appearance preview, apply changed settings, and reopen the dialog to verify that the selections persisted. For changes to sensor handling, check that the readout updates during network activity. [KDE's Plasma widget testing guide](https://develop.kde.org/docs/plasma/widget/testing/)

## Submit a pull request

1. Create a branch for the change.
2. Keep the change focused and update the documentation if behavior or setup changes.
3. Open a pull request with the problem, the change, and the checks you ran. Link any related issue and attach screenshots for visible changes.

## Release

Follow [RELEASING.md](RELEASING.md) to build, test, and submit a KDE Store release.
