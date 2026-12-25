#!/bin/zsh
set -e
cd "${0:a:h}"

args=()
for platform in iOS VisionOS TVOS; do
  args+=(-framework "$PWD/$platform/arm64/libDawn.framework")
done

for platform in VisionOSSimulator TVOSSimulator Catalyst Simulator Mac; do
  framework="$PWD/$platform/Universal/libDawn.framework"
  mkdir -p "$platform/Universal"
  rm -rf "$framework"
  cp -a "$platform/x64/libDawn.framework" "$framework"
  binary="$framework/libDawn"
  if [[ $platform == Mac || $platform == Catalyst ]]; then
    binary="$framework/Versions/A/libDawn"
  fi
  lipo -create "$platform/arm64/libDawn.framework/libDawn" \
    "$platform/x64/libDawn.framework/libDawn" -output "$binary"
  args+=(-framework "$framework")
done
xcodebuild -create-xcframework "${args[@]}" -output libDawn.xcframework
