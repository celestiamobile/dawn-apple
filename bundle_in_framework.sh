#!/bin/zsh
set -e
root=${0:a:h}
cd "$1"

framework=libDawn.framework
version="$framework/Versions/A"
mkdir -p "$version/Resources"
cp libDawn.dylib "$version/libDawn"
install_name_tool -id "@rpath/$version/libDawn" "$version/libDawn"
ln -sfn A "$framework/Versions/Current"
ln -sfn Versions/Current/Resources "$framework/Resources"
ln -sfn Versions/Current/libDawn "$framework/libDawn"
zsh -e "$root/generate_info_plist.sh" "$root/Info.plist" \
  "$PWD/$version/Resources/Info.plist" org.chromium.ost.libDawn libDawn 13.0
