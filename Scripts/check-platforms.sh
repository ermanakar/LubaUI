#!/bin/bash
# Generic simulator destinations only need each SDK, not a booted device.
set -euo pipefail
cd "$(dirname "$0")/.."
sdks=$(xcodebuild -showsdks)
for entry in tvOS:appletvsimulator watchOS:watchsimulator visionOS:xrsimulator; do
    platform="${entry%:*}"
    sdk="${entry#*:}"
    if ! grep -q -- "-sdk $sdk" <<< "$sdks"; then
        echo "::warning::Missing $platform simulator SDK. This build remains unverified."
        if [[ "$*" == "--require-all" ]]; then exit 1; fi
        continue
    fi
    echo "Building for $platform"
    xcodebuild build -scheme LubaUI -destination "generic/platform=$platform Simulator" \
        -derivedDataPath "${LUBA_SDK_BUILD:-.build/platforms}" -jobs 3 \
        -skipMacroValidation CODE_SIGNING_ALLOWED=NO ARCHS="$(uname -m)" | tail -15
done
