#!/bin/bash
set -euo pipefail

label=$1
app_dir=$(cd "$(dirname "$0")/.." && pwd)
cd "$app_dir"
qa_dir="$app_dir/QA/contracts"
mkdir -p "$qa_dir"
result="$qa_dir/$label.xcresult"
derived="$app_dir/Build/ContractQA"
: "${GF_SIMULATOR_UDID:?Run under gf/genesis/simulator_pool.py}"

xcodebuild -project PetalWorks.xcodeproj -scheme PetalWorks \
    -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO \
    -derivedDataPath "$derived" -resultBundlePath "$result" \
    CODE_SIGNING_ALLOWED=NO \
    -only-testing:SyrupChecks/Yx/testJellyContractJourney \
    -only-testing:SyrupChecks/Yx/testPackAndDeliverExistingOrder \
    -only-testing:SyrupChecks/Yx/testEveryJellyContractHasDeterministicZeroDefectSolution \
    -only-testing:SyrupChecks/Yx/testBottlenecksAndJellyProgressRoundTrip \
    -only-testing:SyrupChecks/Yx/testWeeklyBlueprintChangesAtMondayMidnightUTC \
    test > "$qa_dir/$label.log" 2>&1 || build_status=$?

container=$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.sweetfactory.app data 2>/dev/null || true)
save="$container/Library/Application Support/PetalLedger/factory.json"
if [[ -n "$container" && -f "$save" ]]; then
    cp "$save" "$qa_dir/$label-save.json"
fi

if [[ -d "$result" ]]; then
    xcrun xcresulttool export attachments --path "$result" --output-path "$qa_dir/$label-attachments"
    xcrun xcresulttool get test-results summary --path "$result" > "$qa_dir/$label-summary.json"
fi
exit "${build_status:-0}"
