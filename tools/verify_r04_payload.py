"""Compare a CARZON R04 debug APK or CI ZIP to the signed reference payload.
This checks content parity. Use apksigner separately for signature verification.
"""
import argparse
import hashlib
import io
from pathlib import Path
from zipfile import ZipFile

REFERENCE = {
    "GLES2": "4b2661917d71b54d2006b47f2086bcac7827a1df4fff95905da17cb76800623e",
    "GLES3": "05e0ee814392d1b072bfceab55d5f8d468d2968df653e99ed5a96061ba0c1046",
}


def verify(apk, renderer):
    names = apk.namelist()
    if len(names) != len(set(names)) or apk.testzip():
        raise SystemExit("Duplicate or damaged APK entry")
    signatures = {n for n in names if n.startswith("META-INF/")}
    if not any(signatures == {"META-INF/MANIFEST.MF", f"META-INF/{alias}.RSA",
                              f"META-INF/{alias}.SF"} for alias in ("CARZONPR", "ANDROIDD")):
        raise SystemExit("Unexpected signing metadata. Review separately.")
    files = sorted(set(names) - signatures)
    manifest = "".join(f"{hashlib.sha256(apk.read(n)).hexdigest()}  {n}\n" for n in files)
    digest = hashlib.sha256(manifest.encode("utf-8")).hexdigest()
    if len(files) != 153 or digest != REFERENCE[renderer]:
        raise SystemExit(f"{renderer} differs from Phase 2.1 R04 ({digest})")
    print(renderer, len(files), "R04 entries match", digest)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path, help="Actions ZIP or individual APK")
    parser.add_argument("--renderer", choices=REFERENCE, help="Required for individual APK")
    args = parser.parse_args()
    with ZipFile(args.archive) as container:
        if args.renderer:
            verify(container, args.renderer)
            return
        if container.testzip() or len(set(container.namelist())) != len(container.namelist()):
            raise SystemExit("Duplicate or damaged archive entry")
        for api in REFERENCE:
            name = f"CARZON-P21-{api}-arm64-debug-04.apk"
            data = container.read(name)
            if hashlib.sha256(data).hexdigest() != container.read(name + ".sha256").decode().split()[0]:
                raise SystemExit(f"Invalid checksum for {name}")
            with ZipFile(io.BytesIO(data)) as apk:
                verify(apk, api)


if __name__ == "__main__":
    main()
