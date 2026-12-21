#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
if [[ $# -ne 2 || ! "$1" =~ ^--(record|check|capture)$ ]]; then
    echo "Usage: $0 --check|--capture|--record <iPhone simulator UDID>" >&2
    exit 2
fi
root="$PWD/.build/visual-regression"
mkdir -p "$root"
run="$(mktemp -d "$root/run-XXXXXX")"
echo "Visual test results: $run"
xcodebuild test -scheme LubaUI-Package \
    -destination "platform=iOS Simulator,id=$2" \
    -derivedDataPath "${LUBA_DERIVED_DATA:-$root/DerivedData}" \
    -resultBundlePath "$run/Matrix.xcresult" -parallel-testing-enabled NO \
    -only-testing:LubaUITests/VisualRegressionTests \
    -only-testing:LubaUITests/InteractionRegressionTests \
    -jobs 3 -skipMacroValidation | tee "$run/build.log" | tail -40
xcrun xcresulttool export attachments --path "$run/Matrix.xcresult" --output-path "$run/Images"
xcrun swift Scripts/compare-visuals.swift "$run/Images" "$PWD/Tests/VisualBaselines" "$1"
