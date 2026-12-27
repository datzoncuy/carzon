"""Prepare a pinned Godot editor in an isolated, user-writable directory."""
from pathlib import Path
import argparse, hashlib, json, os, subprocess, zipfile

root = Path(__file__).resolve().parents[1]
lock = json.loads((root / 'cloud/dependencies.json').read_text())
args = argparse.ArgumentParser()
args.add_argument('--android', action='store_true')
args.add_argument('--windows', action='store_true')
cfg = args.parse_args()
home = Path(os.environ.get('CARZON_HOME', root / '.tools')).resolve()
home.mkdir(exist_ok=True, parents=True)

def check(path, key):
    with path.open('rb') as src:
        sha = hashlib.file_digest(src, 'sha256').hexdigest()
    if sha != lock['sha256'][key]:
        raise SystemExit('Unexpected dependency hash: ' + key)

def download(key):
    dest = home / key
    if not dest.is_file():
        tmp = dest.with_suffix(dest.suffix + '.part')
        subprocess.run(['curl.exe' if cfg.windows else 'curl','--proto','=https',
                        '--proto-redir','=https','-fLsS','--retry','3','--max-time','480',
                        '-o',str(tmp),lock['godot_url'] + key],check=True)
        check(tmp, key)
        tmp.replace(dest)
    check(dest, key)
    return zipfile.ZipFile(dest)

exe = 'Godot_v3.6.3-stable_' + ('win64.exe' if cfg.windows else 'x11.64')
with download(exe + '.zip') as archive:
    binary = Path(archive.extract(exe, home))
binary.chmod(0o755)
(home / '_sc_').touch()
config = home / 'editor_data'
config.mkdir(exist_ok=True)
if cfg.android:
    tpl = config / 'templates/3.6.3.stable'
    tpl.mkdir(parents=True,exist_ok=True)
    with download('Godot_v3.6.3-stable_export_templates.tpz') as archive:
        for member in ('android_debug.apk','android_release.apk','version.txt'):
            (tpl / member).write_bytes(archive.read('templates/' + member))
    check(tpl / 'android_debug.apk','templates/android_debug.apk')
print('Verified Godot dependencies',lock['version'])
