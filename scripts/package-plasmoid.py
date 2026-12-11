#!/usr/bin/env python3
"""Build the versioned KDE Store archive from the local widget sources."""

import json
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    package = root / "package"
    contents = package / "contents"
    metadata = package / "metadata.json"
    if not (contents / "ui/main.qml").is_file():
        raise FileNotFoundError(contents / "ui/main.qml")
    version = json.loads(metadata.read_text(encoding="utf-8"))["KPlugin"]["Version"]
    filename = f"traffic-monitor-{version}.plasmoid"
    if Path(filename).name != filename:
        raise ValueError(f"Invalid package version: {version!r}")

    output_dir = root / "dist"
    output_dir.mkdir(exist_ok=True)
    output = output_dir / filename

    # Build a fresh archive so a rebuild drops files removed from the source.
    with TemporaryDirectory(dir=output_dir) as staging:
        archive_path = Path(staging) / filename
        with ZipFile(archive_path, "w", compression=ZIP_DEFLATED) as archive:
            archive.write(metadata, "metadata.json")
            archive.write(root / "LICENSE", "LICENSE")
            for file in sorted(contents.rglob("*")):
                relative = file.relative_to(package)
                if file.is_symlink() or not file.is_file():
                    continue
                if all(not part.startswith(".") for part in relative.parts):
                    archive.write(file, relative)
        archive_path.replace(output)
    print(output)


if __name__ == "__main__":
    main()
