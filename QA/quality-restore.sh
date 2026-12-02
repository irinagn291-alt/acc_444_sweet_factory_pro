#!/bin/bash
set -euo pipefail
app_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$app_dir"
: "${GF_SIMULATOR_UDID:?Run under gf/genesis/simulator_pool.py}"
label=${1:-iPhone-narrow-restore}
status=0
JELLY_TEST_ONLY=testRestoreExportAndNarrowPacker JELLY_RECORD_ONBOARDING=0 \
    bash QA/diorama-qa.sh "$label" || status=$?
container=$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.sweetfactory.app data 2>/dev/null || true)
python3 - "$label" "$container" "$status" <<'PY'
import json
from pathlib import Path
import shutil
import sys

label, container, status = sys.argv[1:]
qa = Path("QA/diorama")
attachments = qa / f"{label}-attachments"
output = Path("QA/quality")
for suffix in ("log", "summary.json", "export.log"):
    artifact = qa / f"{label}-{suffix}" if suffix != "log" else qa / f"{label}.log"
    if artifact.is_file():
        shutil.copyfile(artifact, output / artifact.name)

wanted = {
    "restore-mutated-peach": "iphone-restore-mutated.png",
    "restore-apply-json": "iphone-restore-apply.png",
    "restore-persisted-after-launch": "iphone-restore-persisted.png",
    "narrow-packer-compact": "iphone-narrow-packer-compact.png",
    "narrow-packer-rapid": "iphone-narrow-packer-rapid.png",
}
manifest = attachments / "manifest.json"
saved = set()
if manifest.is_file():
    for test in json.loads(manifest.read_text()):
        for art in test["attachments"]:
            for name, target in wanted.items():
                if art["suggestedHumanReadableName"].startswith(f"{name}_"):
                    shutil.copyfile(attachments / art["exportedFileName"], output / target)
                    saved.add(name)

if status == "0":
    assert container and saved == set(wanted), (container, saved)
    root = Path(container)
    export = next(root.parents[2].rglob("Sweet Factory - Records.json"))
    envelope = json.loads(export.read_text())
    assert envelope["format"] == "com.sweetfactory.app/1"
    original = envelope["payload"]
    active = json.loads((root / "Library/Application Support/PetalLedger/factory.json").read_text())
    assert sorted(original["seen"]) == sorted(active["seen"]) == [0]
    assert [line["id"] for line in original["lines"]] == [line["id"] for line in active["lines"]]
    (output / f"{label}-state.log").write_text(
        "Exported envelope decoded from Files: com.sweetfactory.app/1\n"
        "Exported and relaunched active save both contain only recipe ID 0.\n"
        "Exported and relaunched active save contain the same production line IDs.\n"
    )
PY
exit "$status"
