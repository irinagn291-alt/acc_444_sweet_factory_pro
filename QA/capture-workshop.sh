#!/bin/bash
set -euo pipefail
app_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$app_dir"
: "${GF_SIMULATOR_UDID:?Run under the factory simulator pool}"
output=QA/quality
mkdir -p "$output"
xcrun simctl boot "$GF_SIMULATOR_UDID" 2>/dev/null || true
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b > "$output/iphone-boot.log" 2>&1
SIMCTL_CHILD_GF_QA_SILENT=1 SIMCTL_CHILD_WINQUIZ_QA_SILENT=1 \
    python3 /tmp/gf-home-now.py > "$output/shared-home-captures.log" 2>&1 || true
xcrun simctl install "$GF_SIMULATOR_UDID" Build/BrandVerification/Build/Products/Sketch-iphonesimulator/PetalWorks.app
xcrun simctl launch "$GF_SIMULATOR_UDID" com.sweetfactory.app -silent-qa -AppleLanguages '(en-US)' -AppleLocale en_US -jellyOnboardingCompleted YES
container=$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.sweetfactory.app data)
ledger="$container/Library/Application Support/PetalLedger/factory.json"
for attempt in {1..32}; do
    if [[ -f "$ledger" ]] && python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); sys.exit(not any(d["stock"]))' "$ledger"; then
        xcrun simctl io "$GF_SIMULATOR_UDID" screenshot "$output/iphone-workshop-en-US.png"
        python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print({k:d[k] for k in ("coins","stock","shipped")})' "$ledger" > "$output/iphone-workshop-state.txt"
        if [[ "${1:-}" != --home-only ]]; then
            xcrun simctl shutdown "$GF_SIMULATOR_UDID"
            factory=$(cd "$app_dir/../../../.." && pwd)
            python3 "$factory/gf/genesis/simulator_pool.py" 4671120C-F54F-4008-A170-413F94D007D6 \
                bash "$app_dir/QA/quality-ipad.sh"
        fi
        exit 0
    fi
    sleep 1
done
exit 1
