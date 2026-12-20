"""Check dashboard isolation in built RefugeNext APKs and Windows ZIPs."""

import argparse
from pathlib import Path
from zipfile import ZipFile


SDK = Path(__file__).resolve().parents[1] / "lib/src/lan/sc"
NOTICES = {
    "StarCitizen-SDK-LICENSE.txt": SDK / "LICENSE",
    "StarCitizen-SDK-NOTICE.txt": SDK / "StarCitizen-SDK-NOTICE.txt",
}


def check(path: Path, candidate: bool) -> None:
    def require(ok: bool, message: str) -> None:
        if not ok:
            raise SystemExit(f"{path}: {message}")

    with ZipFile(path) as bundle:
        files = {s.replace("\\", "/"): s for s in bundle.namelist()}
        windows = "refuge_next.exe" in files
        require(windows or "AndroidManifest.xml" in files, "expected Windows ZIP or APK")
        folder = "data" if windows else "assets"
        for name, source in NOTICES.items():
            entry = files.get(f"{folder}/{name}")
            if candidate:
                require(entry is not None and bundle.read(entry) == source.read_bytes(),
                        f"missing or outdated {name}")
            else:
                require(entry is None, f"unexpected {name}")
        if windows:
            exe = bundle.read(files["refuge_next.exe"])
            require((b"vip.kirakira.refuge_next/game" in exe) == candidate,
                    "unexpected Windows bridge configuration")
            require("星河避难所".encode("utf-16le") in exe, "unexpected Windows product")
            libraries = ["data/app.so"]
        else:
            manifest = bundle.read(files["AndroidManifest.xml"])
            camera = "android.permission.CAMERA"
            require(any(camera.encode(enc) in manifest for enc in ("utf-8", "utf-16le"))
                    == candidate, "unexpected camera permission")
            libraries = [s for s in files if s.startswith("lib/") and s.endswith("/libapp.so")]
        require(bool(libraries), "missing application library")
        for name in libraries:
            data = bundle.read(files[name])
            for tag in (b"RefugeLAN/", b"sc.game.telemetry.v1"):
                require((tag in data) == candidate, f"{name} unexpected {tag!r} configuration")
            if candidate:
                require(b"refuge_dashboard_v3" in data, f"{name} missing candidate protocol")
        print(f"OK  {path.name}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--candidate", action="store_true")
    parser.add_argument("archives", type=Path, nargs="+")
    args = parser.parse_args()
    for archive in args.archives:
        check(archive, args.candidate)
