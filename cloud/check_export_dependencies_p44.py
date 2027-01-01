"""Fail fast if Godot's scene dependency discovery omits runtime scripts in exports."""
import argparse
from pathlib import Path
from zipfile import ZipFile

parser=argparse.ArgumentParser()
parser.add_argument("archives", nargs="+", type=Path)
args=parser.parse_args()
root=Path(__file__).resolve().parents[1]/"argent21"
scripts=sorted(p.stem for p in root.glob("*.gd"))
assert len(scripts)==54, scripts
for archive in args.archives:
    with ZipFile(archive) as z:
        assert z.testzip() is None, f"corrupt ZIP: {archive}"
        names=set(z.namelist())
        prefix="assets/" if archive.suffix==".apk" else ""
        missing=[prefix+stem+ext for stem in scripts for ext in (".gdc",".gd.remap") if prefix+stem+ext not in names]
        assert not missing, f"{archive.name}: missing compiled runtime dependencies: {missing}"
        for stem in scripts:
            assert z.getinfo(prefix+stem+".gdc").file_size>0
            assert ("res://"+stem+".gdc").encode() in z.read(prefix+stem+".gd.remap")
        assert prefix+"main.tscn" in names and prefix+"boot.tscn" in names
        assert not any(n.startswith(prefix+"tests/") for n in names), "test resources leaked"
        print(f"DEPENDENCY PACK PASS {archive.name}: {len(scripts)} compiled/remapped runtime scripts")
