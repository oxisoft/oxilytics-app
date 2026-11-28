"""Upload a signed Android App Bundle to Google Play, INTERNAL track only.

Used by .gitea/workflows/mobile-release.yml on the `hermes` runner.
OxiSoft CI/CD standard template (skill oxisoft-app-ci-cd).

  python play_upload_internal.py <app-release.aab> <versionName>

Env PLAY_PACKAGE: application id (set in the workflow env).
Env PLAY_SA_FILE: path to the Play service-account JSON (written from the
PLAY_SA_JSON repo secret into the job's temp dir, deleted after the job).

Only the internal track is ever touched. Promoting to closed/open/production
stays a human decision in the Play Console.
"""
import os
import sys

from google.oauth2 import service_account
from googleapiclient.discovery import build
from googleapiclient.http import MediaFileUpload

PKG = os.environ["PLAY_PACKAGE"]
TRACK = "internal"

aab, name = sys.argv[1], sys.argv[2]

# Release notes users and testers see, one file per store language in the app repo
# (version without +build, max 500 chars each):
#   docs/store/release_notes/<version>.txt          -> en-US
#   docs/store/release_notes/<version>.<lang>.txt   -> <lang> (Play code, e.g. de-DE, ja-JP)
# Every language the Play listing has must have notes (Alex 2026-11-26: never English
# only), checked against the live listing below. Missing file = no upload.
_ver = name.split("+")[0].split(" ")[0]
_dir = os.path.join("docs", "store", "release_notes")  # cwd = app checkout
_en = os.path.join(_dir, f"{_ver}.txt")
if not os.path.exists(_en):
    sys.exit(f"missing release notes: {_en}")
NOTES = {"en-US": open(_en, encoding="utf-8").read().strip()}
for f in sorted(os.listdir(_dir)):
    if f.startswith(_ver + ".") and f.endswith(".txt") and f != f"{_ver}.txt":
        NOTES[f[len(_ver) + 1:-4]] = open(os.path.join(_dir, f), encoding="utf-8").read().strip()
for lang, text in NOTES.items():
    assert 0 < len(text) <= 500, f"{lang} release notes must be 1..500 chars, got {len(text)}"
creds = service_account.Credentials.from_service_account_file(
    os.environ["PLAY_SA_FILE"], scopes=["https://www.googleapis.com/auth/androidpublisher"])
svc = build("androidpublisher", "v3", credentials=creds, cache_discovery=False)
edits = svc.edits()

eid = edits.insert(packageName=PKG, body={}).execute()["id"]
try:
    listed = {l["language"] for l in edits.listings().list(packageName=PKG, editId=eid).execute().get("listings", [])}
    missing = sorted(listed - set(NOTES))
    assert not missing, f"release notes missing for listing languages {missing}: add {_dir}/{_ver}.<lang>.txt"
    print(f"release notes: {sorted(NOTES)}")
    existing = {int(b["versionCode"]) for b in
                edits.bundles().list(packageName=PKG, editId=eid).execute().get("bundles", [])}
    bundle = edits.bundles().upload(
        packageName=PKG, editId=eid,
        media_body=MediaFileUpload(aab, mimetype="application/octet-stream", resumable=True),
    ).execute()
    code = int(bundle["versionCode"])
    assert code not in existing, f"versionCode {code} already on Play"
    print(f"uploaded bundle versionCode={code} sha1={bundle['sha1']}")
    edits.tracks().update(packageName=PKG, editId=eid, track=TRACK, body={
        "track": TRACK,
        "releases": [{"name": name, "versionCodes": [str(code)], "status": "completed",
                      "releaseNotes": [{"language": l, "text": t} for l, t in NOTES.items()]}],
    }).execute()
    edits.commit(packageName=PKG, editId=eid).execute()
    print(f"committed: {name} ({code}) on track '{TRACK}'")
except Exception:
    edits.delete(packageName=PKG, editId=eid).execute()
    raise

# Read back from a fresh edit: the track must now list this version code.
# The commit above already succeeded, so a transient Play error here (503 seen
# right after a commit) is retried and never fails a good upload.
import time

for attempt in range(5):
    try:
        eid = edits.insert(packageName=PKG, body={}).execute()["id"]
        t = edits.tracks().get(packageName=PKG, editId=eid, track=TRACK).execute()
        edits.delete(packageName=PKG, editId=eid).execute()
        break
    except Exception as e:  # noqa: BLE001
        print(f"read-back attempt {attempt + 1} failed: {e}")
        time.sleep(15 * (attempt + 1))
else:
    print("WARNING: upload committed but read-back did not complete; check Play Console")
    raise SystemExit(0)
codes = [c for r in t.get("releases", []) for c in r.get("versionCodes", [])]
assert str(code) in codes, f"read-back failed: {codes}"
print(f"verified: internal track now has {codes}")
