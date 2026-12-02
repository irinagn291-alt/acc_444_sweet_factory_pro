#!/bin/bash
set -euo pipefail

label=$1
companion_template=${2:-}
companion_label=${3:-}
app_dir=$(cd "$(dirname "$0")/.." && pwd)
factory=$(cd "$app_dir/../../../.." && pwd)
cd "$app_dir"
qa_dir="$app_dir/QA/diorama"
mkdir -p "$qa_dir"
result="$qa_dir/$label.xcresult"
: "${GF_SIMULATOR_UDID:?Run under gf/genesis/simulator_pool.py}"
if [[ -f "$qa_dir/$label-summary.json" ]]; then
    echo "Evidence already saved for $label. Use a new label for a repeat."
    exit 0
fi

derived="$app_dir/Build/BrandVerification"
built="$derived/Build/Products/Sketch-iphonesimulator/PetalWorks.app"
rebuilt=0
if [[ ! -x "$built/PetalWorks" ]] || [[ -n "$(find Sources Tests Resources Widgets PetalWorks.xcodeproj -type f -newer "$built/PetalWorks" -print -quit)" ]]; then
    xcodebuild -project PetalWorks.xcodeproj -scheme PetalWorks -configuration Sketch \
        -destination 'generic/platform=iOS Simulator' -jobs 2 -derivedDataPath "$derived" \
        CODE_SIGNING_ALLOWED=NO build-for-testing > "$qa_dir/$label-build.log" 2>&1
    rebuilt=1
fi

tests=()
if [[ -n "${JELLY_TEST_ONLY:-}" ]]; then
    tests+=("-only-testing:SyrupChecks/Yx/$JELLY_TEST_ONLY")
fi

xcrun simctl boot "$GF_SIMULATOR_UDID" 2>/dev/null || true
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b > "$qa_dir/$label-boot.log" 2>&1

recorder=
if [[ "$label" == iPhone* && "${JELLY_RECORD_ONBOARDING:-1}" == 1 ]]; then
    date +%s > "$qa_dir/$label-video-start"
    xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 --force "$qa_dir/$label-onboarding-raw.mov" > "$qa_dir/$label-video.log" 2>&1 &
    recorder=$!
    (
        for ((check = 0; check < 150; check++)); do
            if grep -F 'testFirstLaunchOnboarding]' "$qa_dir/$label.log" 2>/dev/null | grep -Eq 'passed|failed'; then
                sleep 1
                kill -INT "$recorder" 2>/dev/null || true
                break
            fi
            sleep 1
        done
    ) &
    watcher=$!
fi

status=0
xcodebuild -project PetalWorks.xcodeproj -scheme PetalWorks \
    -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO -jobs 2 \
    -derivedDataPath "$app_dir/Build/BrandVerification" -resultBundlePath "$result" \
    CODE_SIGNING_ALLOWED=NO ${tests[@]+"${tests[@]}"} test-without-building > "$qa_dir/$label.log" 2>&1 || status=$?

if [[ -n "$recorder" ]]; then
    kill "$watcher" 2>/dev/null || true
    kill -INT "$recorder" 2>/dev/null || true
    for ((check = 0; check < 5; check++)); do
        kill -0 "$recorder" 2>/dev/null || break
        sleep 1
    done
    kill -TERM "$recorder" 2>/dev/null || true
    wait "$recorder" || true
fi
built="$app_dir/Build/BrandVerification/Build/Products/Sketch-iphonesimulator/PetalWorks.app"
if [[ -d "$built" ]]; then
    python3 "$app_dir/QA/verify-brand.py" "$built" > "$qa_dir/$label-brand.log" 2>&1 || status=1
fi
container=$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.sweetfactory.app data 2>/dev/null || true)
if [[ -n "$container" ]]; then
    device_data=$(cd "$container/../../.." && pwd)
    exported=$(find "$device_data" -name 'Sweet Factory - Records.json' -print -quit 2>/dev/null || true)
    if [[ -n "$exported" ]]; then
        python3 -c 'import json,sys; p=json.load(open(sys.argv[1])); assert p["format"]=="com.sweetfactory.app/1"; print("Sweet Factory - Records.json verified")' \
            "$exported" > "$qa_dir/$label-export.log" 2>&1 || status=1
    fi
fi
if [[ -d "$result" ]]; then
    xcrun xcresulttool export attachments --path "$result" --output-path "$qa_dir/$label-attachments" || status=1
    xcrun xcresulttool get test-results summary --path "$result" > "$qa_dir/$label-summary.json" || status=1
fi

if [[ -n "$recorder" && -s "$qa_dir/$label-onboarding-raw.mov" ]]; then
    media_tools=$(mktemp -d)
    if swiftc -module-cache-path "$media_tools/cache" "$app_dir/QA/trim-diorama-onboarding.swift" \
        -o "$media_tools/trim" > "$qa_dir/$label-video-export.log" 2>&1; then
        "$media_tools/trim" "$qa_dir/$label-onboarding-raw.mov" "$qa_dir/$label-video-start" \
            "$qa_dir/$label.log" "$qa_dir/$label-onboarding.mp4" testFirstLaunchOnboarding \
            >> "$qa_dir/$label-video-export.log" 2>&1 || true
    fi
fi

if [[ "$label" == iPhone-verified ]]; then
    xcrun simctl terminate "$GF_SIMULATOR_UDID" com.sweetfactory.app 2>/dev/null || true
    xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 --force \
        "$qa_dir/$label-launch.mov" > "$qa_dir/$label-launch-video.log" 2>&1 &
    launch_recorder=$!
    sleep 1
    xcrun simctl launch "$GF_SIMULATOR_UDID" com.sweetfactory.app -silent-qa \
        > "$qa_dir/$label-launch.log" 2>&1 || true
    sleep 2
    kill -INT "$launch_recorder" 2>/dev/null || true
    for ((check = 0; check < 5; check++)); do
        kill -0 "$launch_recorder" 2>/dev/null || break
        sleep 1
    done
    kill -TERM "$launch_recorder" 2>/dev/null || true
    wait "$launch_recorder" || true
fi

if [[ -n "$companion_template" && ! -f "$qa_dir/$companion_label-summary.json" ]]; then
    xcrun simctl shutdown "$GF_SIMULATOR_UDID" 2>/dev/null || true
    python3 "$factory/gf/genesis/simulator_pool.py" "$companion_template" bash "$app_dir/QA/diorama-qa.sh" "$companion_label" || status=$?
fi
phone_result=iPhone
if [[ "$label" == iPad && "$rebuilt" == 1 && -f "$qa_dir/iPhone-summary.json" ]]; then
    # Stay in the same factory lease when a fix has superseded the first phone binary.
    xcrun simctl shutdown "$GF_SIMULATOR_UDID" 2>/dev/null || true
    python3 "$factory/gf/genesis/simulator_pool.py" AE9C227D-E14A-432A-A75E-3B92932BEBA2 \
        bash "$app_dir/QA/diorama-qa.sh" iPhone-verified || status=$?
fi
if [[ -f "$qa_dir/iPhone-verified-attachments/manifest.json" ]]; then
    phone_result=iPhone-verified
fi
if [[ -f "$qa_dir/$phone_result-attachments/manifest.json" && -f "$qa_dir/iPad-attachments/manifest.json" && ! -f "$qa_dir/overview.png" ]]; then
    python3 "$app_dir/QA/diorama-overview.py" "$phone_result" iPad > "$qa_dir/overview.log" 2>&1 || true
fi
exit "$status"
