#!/bin/bash
set -euo pipefail
base=$(cd "$(dirname "$0")/.." && pwd)
cd "$base"
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
label=${1:-iPhone}
xcrun simctl boot "$GF_SIMULATOR_UDID"
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b
result=0
xcodebuild -project PetalWorks.xcodeproj -scheme PetalWorks -configuration Sketch -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO -derivedDataPath Build/Derived -resultBundlePath "QA/$label.xcresult" CODE_SIGNING_ALLOWED=NO test > "QA/$label-tests.log" 2>&1 || result=$?
mkdir -p "QA/$label-attachments"
if [ -d "QA/$label.xcresult" ]; then
  xcrun xcresulttool export attachments --path "QA/$label.xcresult" --output-path "QA/$label-attachments" || true
fi
xcrun simctl launch "$GF_SIMULATOR_UDID" com.sweetfactory.app -silent-qa || true
xcrun simctl io "$GF_SIMULATOR_UDID" screenshot "QA/$label-final.png" || true
container=$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.sweetfactory.app data) || container=""
if [ -n "$container" ] && [ -f "$container/Library/Application Support/PetalLedger/factory.json" ]; then
  cp "$container/Library/Application Support/PetalLedger/factory.json" "QA/$label-save.json"
fi
if [ "$result" -eq 0 ]; then
  case "$label" in
    iPhone*) touch QA/phone-passed ;;
    iPad*) touch QA/tablet-passed ;;
  esac
fi
# A single owned QA session may check both form factors sequentially.
# The nested pool inherits the lease from the parent helper; no lock is bypassed.
factory=$(cd "$base/../../../.." && pwd)
case "$label" in
  iPhone)
    if [ ! -f QA/tablet-passed ]; then
      xcrun simctl shutdown "$GF_SIMULATOR_UDID"
      python3 "$factory/gf/genesis/simulator_pool.py" 4671120C-F54F-4008-A170-413F94D007D6 bash "$base/QA/foreground.sh" iPad-Chained || result=$?
    fi ;;
  iPad-Retry)
    if [ ! -f QA/phone-passed ]; then
      xcrun simctl shutdown "$GF_SIMULATOR_UDID"
      python3 "$factory/gf/genesis/simulator_pool.py" AE9C227D-E14A-432A-A75E-3B92932BEBA2 bash "$base/QA/foreground.sh" iPhone-Chained || result=$?
    fi ;;
esac
exit "$result"
