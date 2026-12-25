#!/bin/zsh
set -e
cd "${0:a:h}/angle"

if [[ $# != 2 || ! -f "../$1.$2.args.gn" ]]; then
  echo "Usage: $0 PLATFORM ARCH" >&2
  exit 1
fi

platform=$1
out="out/$platform/$2"
mkdir -p "$out"
compiler=$(xcrun --sdk macosx --find clang)
resources=$("$compiler" -print-resource-dir)
cat "../$platform.$2.args.gn" ../dawn.args.gn > "$out/args.gn"
cat >> "$out/args.gn" <<EOF
clang_base_path = "${compiler:h:h}"
clang_version = "${resources:t}"
EOF
buildtools/mac/gn gen "$out" --fail-on-unused-args
third_party/ninja/ninja -j${JOBS:-4} -C "$out" libDawn

framework="$out/libDawn.framework"
if [[ $platform == Mac ]]; then
  zsh ../bundle_in_framework.sh "$out"
fi
if [[ $platform == Mac || $platform == Catalyst ]]; then
  contents="$framework/Versions/A"
  plist="$contents/Resources/Info.plist"
  ln -sfn Versions/Current/Headers "$framework/Headers"
  ln -sfn Versions/Current/Modules "$framework/Modules"
else
  contents="$framework"
  plist="$contents/Info.plist"
fi
plutil -replace CFBundleShortVersionString -string 1.0 "$plist"
rm -rf "$contents/Headers" "$contents/Modules"
mkdir -p "$contents/Headers"
zsh ../create_dawn_headers.sh "$out" "$contents/Headers"
cp -R ../resources/libDawn/Modules "$contents/"

xcrun --sdk macosx clang++ -std=c++20 -fsyntax-only -x c++ -F"$out" - <<'EOF'
#include <libDawn/webgpu.h>
#include <libDawn/webgpu_cpp.h>
#include <libDawn/webgpu_cpp_print.h>
EOF

tar -czf dawn.tar.gz "$framework"
