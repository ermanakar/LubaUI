#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# != 1 || -z "$1" ]]; then
    echo "Usage: bash Scripts/check-showcase.sh <iPhone or iPad simulator UDID>" >&2
    exit 2
fi

xcodebuild test -project LubaUIShowcase/LubaUIShowcase.xcodeproj \
    -scheme LubaUIShowcase -configuration Debug \
    -destination "platform=iOS Simulator,id=$1" \
    -derivedDataPath "${LUBA_SHOWCASE_DATA:-$PWD/.build/showcase-ui}" \
    -parallel-testing-enabled NO -jobs 3 -skipMacroValidation \
    -only-testing:LubaUIShowcaseUITests/ShowcaseAccessibilityTests \
    -test-timeouts-enabled YES -default-test-execution-time-allowance 120 \
    | awk '/VoiceOver output|Test Case |Test Suite |Executed [0-9]|error:|warning:|TEST (SUCCEEDED|FAILED)|[.]xcresult$/ { print; fflush() }'
