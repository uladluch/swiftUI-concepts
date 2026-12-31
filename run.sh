#!/bin/sh
# sh run.sh LuchDev [simulator udid]: build a concept, install it on the open simulator and start it.
C=${1:?"Name a concept: $(cd "$(dirname "$0")" && ls -d */ | tr -d / | tr '\n' ' ')"}; D=${2:-booted}
cd "$(dirname "$0")/$C" || exit 1
L=$(mktemp); xcodebuild -project "$C.xcodeproj" -scheme "$C" -destination "generic/platform=iOS Simulator" ARCHS=arm64 build >"$L" 2>&1 || { grep -E "error:|BUILD" "$L" | sort -u; exit 1; }
grep "warning:" "$L" | sort -u
S=$(xcodebuild -project "$C.xcodeproj" -scheme "$C" -destination "generic/platform=iOS Simulator" -showBuildSettings 2>/dev/null)
A=$(echo "$S" | sed -n 's/^ *CODESIGNING_FOLDER_PATH = //p' | head -1); I=$(echo "$S" | sed -n 's/^ *PRODUCT_BUNDLE_IDENTIFIER = //p' | head -1)
xcrun simctl install "$D" "$A" && xcrun simctl launch --terminate-running-process "$D" "$I"
