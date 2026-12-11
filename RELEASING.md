# Release Traffic Monitor

## Prepare the version

Update `KPlugin.Version` in `package/metadata.json` for each release and keep the package ID stable so Plasma can upgrade existing installations. Use the [automated and manual checks](CONTRIBUTING.md#test-changes) before tagging.

To check the packaged applet locally, build it with Python 3. The script reads the version from the metadata and prints the path in `dist/`. The example uses version `0.1.1`.

```sh
python3 scripts/package-plasmoid.py
kpackagetool6 --type Plasma/Applet --install ./dist/traffic-monitor-0.1.1.plasmoid
```

Use `--upgrade` if Traffic Monitor is already installed.

## Publish a GitHub Release

Commit the version bump and widget changes. From that commit on `main`, push the branch and a tag with the same version, prefixed with `v`.

```sh
git push origin main
git tag -a v0.1.1 -m "Traffic Monitor 0.1.1"
git push origin v0.1.1
```

The **Checks and release** workflow runs the QML tests, checks the tag against `KPlugin.Version`, and publishes a GitHub Release with the `.plasmoid` attached. [GitHub Actions](https://github.com/shaadahmmed/kde-traffic-monitor/actions/workflows/checks.yml), [GitHub Releases](https://github.com/shaadahmmed/kde-traffic-monitor/releases)

## Update KDE Store

1. Download the `.plasmoid` attached to the new GitHub Release.
2. Edit the existing Traffic Monitor product. Update the listing version and release notes, and upload the new `.plasmoid` under **Files**. Enter the same file version and archive a superseded package if the Store still shows it as active. [Traffic Monitor on KDE Store](https://store.kde.org/p/2383974/)
3. Save the changes. Check the download while signed out, then verify the update through Plasma's **Get New Widgets**.

### Listing details

| Field | Value |
| --- | --- |
| Product Name | Traffic Monitor |
| Category | Plasma 6 Extensions → Plasma 6 Monitoring |
| Product Description | Paste the description below. |
| Tags | `plasma6`, `plasmoid`, `network`, `traffic-monitor`, `bandwidth`, `panel` |
| Version | Match `KPlugin.Version` in the uploaded package. |
| Link to source code | [Traffic Monitor on GitHub](https://github.com/shaadahmmed/kde-traffic-monitor) |
| Product Original or Modification | Select **Original** if Traffic Monitor was created independently. If it was adapted from another widget, select **Modification** and link to the original. |
| License | MIT |
| Please add credit | If this is a general credits field, enter “Traffic Monitor contributors. Uses KDE Plasma and KDE System Monitor (KSysGuard).” If it asks for the original product link, leave it blank for an original widget. |
| Product Logo | [Traffic Monitor logo](assets/traffic-monitor-logo.png) |
| Gallery Pictures | [Close-up preview](assets/traffic-monitor-preview.png), [Plasma desktop screenshot](assets/traffic-monitor-plasma.png) |
| Product homepage | Use the [GitHub project page](https://github.com/shaadahmmed/kde-traffic-monitor). |
| Product on Facebook | Leave blank unless the project has a Facebook page. |
| Product on X | Leave blank unless the project has an X profile. |

**Description**

> See live download and upload speeds on your KDE Plasma 6 panel. Traffic Monitor shows aggregate network activity using KDE System Monitor sensors.
>
> Choose byte or bit units, change the direction characters and font, and set the refresh interval. The readout fits horizontal and vertical panels, and the settings dialog includes a live preview.
>
> Requires KDE Plasma 6 and the KDE System Monitor sensor library (`libksysguard`). Tested on Plasma 6.8.4 with Qt 6.12.1.
