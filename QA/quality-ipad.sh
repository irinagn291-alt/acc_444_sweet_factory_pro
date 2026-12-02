#!/bin/bash
set -euo pipefail
app_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$app_dir"
label=${1:-iPad-quality}
status=0
JELLY_TEST_ONLY=testBrandInExport bash QA/diorama-qa.sh "$label" || status=$?
python3 - "$label" <<'PY'
import json
from pathlib import Path
import shutil
import sys
qa = Path("QA/diorama")
label = sys.argv[1]
attachments = qa / f"{label}-attachments"
output = Path("QA/quality")
names = {
    "export-picker": "ipad-export-picker.png",
    "export-dismissed": "ipad-export-dismissed.png",
    "import-reviewed": "ipad-import-reviewed.png",
    "packer-label-final": "ipad-packer-label.png",
}
for test in json.loads((attachments / "manifest.json").read_text()):
    for art in test["attachments"]:
        for name, target in names.items():
            if art["suggestedHumanReadableName"].startswith(f"{name}_"):
                shutil.copyfile(attachments / art["exportedFileName"], output / target)
for suffix in ("export.log", "summary.json", "brand.log"):
    source = qa / f"{label}-{suffix}"
    if source.is_file():
        shutil.copyfile(source, output / f"{label}-{suffix}")
PY
python3 - > QA/quality/bundled-audio.log <<'PYTHON'
import hashlib
from pathlib import Path
source = Path("Resources/WorkshopAudio")
bundle = Path("Build/BrandVerification/Build/Products/Sketch-iphonesimulator/PetalWorks.app/WorkshopAudio")
for cue in sorted(source.glob("*.wav")):
    packaged = bundle / cue.name
    assert hashlib.sha256(cue.read_bytes()).digest() == hashlib.sha256(packaged.read_bytes()).digest(), cue
    print(f"{cue.name}: bundled master verified")
PYTHON
test -s "QA/quality/$label-export.log"
exit "$status"
