"""Publish the Google-signed universal APK of a Play build to fdroid.oxisoft.io.

Used by .gitea/workflows/mobile-release.yml after the AAB is uploaded and
confirmed on Play (runs on the `hermes` runner = Oxi's box, where the F-Droid
repo working tree ~/fdroid-repo and its index key live).

    python fdroid_publish.py <versionCode> <versionName> [--dry-run]

--dry-run stops after the checks (steps 1-5) and publishes nothing.

Steps, each a hard stop on failure:
  1. download the Play-generated "signed, universal APK" for that versionCode
     (Play App Signing signature, so F-Droid and Play installs update each other)
  2. check package / versionCode / versionName with aapt2
  3. check the signer against AllowedAPKSigningKeys pinned in the metadata
  4. refuse Play's automatic protection (com.pairip licence wall)
  5. refuse a versionCode not higher than the one already published
  6. copy in, bump CurrentVersion(Code), `fdroid update`, regenerate the
     landing page, `fdroid deploy`, rsync the site
  7. read versionCode back from the LIVE index-v2.json

Env PLAY_PACKAGE, PLAY_SA_FILE as for play_upload_internal.py.
"""
import json
import os
import re
import subprocess
import sys
import tempfile
import time
import urllib.request
from pathlib import Path

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.http import MediaIoBaseDownload

PKG = os.environ["PLAY_PACKAGE"]
REPO = Path.home() / "fdroid-repo"
META = REPO / "metadata" / f"{PKG}.yml"
LIVE_INDEX = "https://fdroid.oxisoft.io/fdroid/repo/index-v2.json"
BT = sorted((Path.home() / "android/build-tools").iterdir(), key=lambda p: [int(x) for x in p.name.split(".")])[-1]

code, name = int(sys.argv[1]), sys.argv[2]
# The CI step runs under umask 077 (for the Play key file). Everything this script
# writes is served publicly, and rsync carries modes to the web root: a 0600
# entry.jar is a 403 for every F-Droid client.
os.umask(0o022)
DRY = "--dry-run" in sys.argv[3:]


def run(*cmd, cwd=None):
    print("+", " ".join(map(str, cmd)))
    return subprocess.run(list(map(str, cmd)), cwd=cwd, check=True, capture_output=True, text=True).stdout


meta = META.read_text()
pins = re.findall(r"^\s*-\s*([0-9a-f]{64})\s*$", meta, re.M)
current = int(re.search(r"^CurrentVersionCode:\s*(\d+)", meta, re.M).group(1))
assert pins, f"no AllowedAPKSigningKeys in {META}"
if code <= current:
    sys.exit(f"versionCode {code} is not higher than the published {current}; nothing to do")

# 1. download
creds = service_account.Credentials.from_service_account_file(
    os.environ["PLAY_SA_FILE"], scopes=["https://www.googleapis.com/auth/androidpublisher"])
api = build("androidpublisher", "v3", credentials=creds, cache_discovery=False)
gen = None
for attempt in range(10):  # Play generates the APKs a little after the upload
    try:
        apks = api.generatedapks().list(packageName=PKG, versionCode=code).execute().get("generatedApks", [])
        gen = next((g for g in apks if g.get("generatedUniversalApk")), None)
    except Exception as e:  # noqa: BLE001
        print(f"generatedapks attempt {attempt + 1}: {e}")
    if gen:
        break
    time.sleep(30)
assert gen, "Play has no universal APK for this versionCode"
tmp = Path(tempfile.mkdtemp()) / f"{PKG}_{code}.apk"
req = api.generatedapks().download_media(packageName=PKG, versionCode=code,
                                         downloadId=gen["generatedUniversalApk"]["downloadId"])
with open(tmp, "wb") as f:
    dl, done = MediaIoBaseDownload(f, req, chunksize=8 * 1024 * 1024), False
    while not done:
        _, done = dl.next_chunk()
print(f"downloaded {tmp.stat().st_size} bytes")

# 2. identity
badging = run(BT / "aapt2", "dump", "badging", tmp).splitlines()[0]
print(badging)
assert f"name='{PKG}'" in badging and f"versionCode='{code}'" in badging and f"versionName='{name}'" in badging, badging

# 3. signer
certs = run(BT / "apksigner", "verify", "--print-certs", tmp)
# apksigner < 37 prints "Signer #1 certificate SHA-256 digest:", 37+ prints
# "V3.0 Signer: certificate SHA-256 digest:" (and a Source Stamp signer we skip).
# After a Play key rotation (v3.1) there are two signers, each with an SDK range:
# "V3.1 Signer: (minSdkVersion=33, ...) certificate SHA-256 digest:". Every one must be pinned.
signers = re.findall(r"^(?:Signer #\d+|V[\d.]+ Signer):?(?: \([^)]*\))? certificate SHA-256 digest: ([0-9a-f]{64})$",
                     certs, re.M)
assert signers, f"no signer digest in apksigner output:\n{certs}"
for signer in signers:
    assert signer in pins, f"signer {signer} not pinned {pins}"
print(f"signers pinned OK ({len(signers)})")

# 4. Play automatic protection
dexes = [n for n in run("unzip", "-Z1", tmp).split() if re.fullmatch(r"classes\d*\.dex", n)]
for d in dexes:
    blob = subprocess.run(["unzip", "-p", str(tmp), d], capture_output=True).stdout
    assert b"Lcom/pairip/" not in blob, f"{d} contains com.pairip (Play automatic protection): not publishing"
print("no pairip licence check")

if DRY:
    tmp.unlink()
    print("dry run: all checks passed, nothing published")
    sys.exit(0)

# 6. publish
dest = REPO / "repo" / tmp.name
dest.write_bytes(tmp.read_bytes())
tmp.unlink()
meta = re.sub(r"^CurrentVersion:.*$", f"CurrentVersion: {name}", meta, flags=re.M)
meta = re.sub(r"^CurrentVersionCode:.*$", f"CurrentVersionCode: {code}", meta, flags=re.M)
META.write_text(meta)
fdroid = Path.home() / ".local/bin/fdroid"
run(fdroid, "update", cwd=REPO)
run("python3", REPO / "render_applist.py", cwd=REPO)
run(fdroid, "deploy", cwd=REPO)
run("rsync", "-a", "--exclude", "fdroid", f"{REPO}/site/", "oxisoft-prod:/var/www/fdroid.oxisoft.io/")

# 7. live check
time.sleep(5)
idx = json.load(urllib.request.urlopen(urllib.request.Request(LIVE_INDEX, headers={"Cache-Control": "no-cache"}), timeout=30))
live = [v["manifest"]["versionCode"] for v in idx["packages"][PKG]["versions"].values()]
assert code in live, f"live index has {live}"
for path in ("entry.jar", f"{PKG}_{code}.apk"):
    st = urllib.request.urlopen(urllib.request.Request(
        f"https://fdroid.oxisoft.io/fdroid/repo/{path}", method="HEAD"), timeout=30).status
    assert st == 200, f"{path} answers {st}"
print("entry.jar and APK served (200)")
print(f"F-Droid: {PKG} {name} ({code}) live; versions served {sorted(live)}")
