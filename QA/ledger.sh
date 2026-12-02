#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=${DEVELOPER_DIR:-/Applications/Xcode.app/Contents/Developer}
frameworks="$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/Library/Frameworks"
support="$DEVELOPER_DIR/Platforms/MacOSX.platform/Developer/usr/lib"
xcrun --sdk macosx swiftc -parse-as-library -F "$frameworks" -I "$support" -L "$support" -Xlinker -rpath -Xlinker "$frameworks" -Xlinker -rpath -Xlinker "$support" Sources/CrumbLedger.swift Tests/SyrupChecks.swift -o Build/LedgerChecks
Build/LedgerChecks > QA/ledger-checks.log 2>&1
