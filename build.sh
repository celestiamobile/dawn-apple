#!/bin/zsh
set -e
cd "${0:a:h}"

if [[ $# != 2 || ! -f "$1.$2.args.gn" ]]; then
  echo "Usage: $0 PLATFORM ARCH" >&2
  exit 1
fi

git clone --depth 1 https://chromium.googlesource.com/chromium/tools/depot_tools.git
export PATH="$PWD/depot_tools:$PATH"
# Pin chromium/8195 so every slice uses the same Dawn revision and headers.
angle_revision=afee95e898397e701e37e8755c95e57811238477
mkdir angle
cd angle
git init -q
git remote add origin https://chromium.googlesource.com/angle/angle
git fetch --depth 1 origin "$angle_revision"
git checkout --detach FETCH_HEAD
python3 scripts/bootstrap.py

sed -i.bak -e "/'third_party\/catapult'\: /,+3d" -e "/'third_party\/llvm\/src'\: /,+3d" -e "/'third_party\/SwiftShader'\: /,+3d" -e "/'third_party\/VK-GL-CTS\/src'\: /,+3d" DEPS
gclient sync --no-history -f -D -R

git -C build apply --ignore-whitespace --whitespace=nowarn ../../chromium.build.apple.patch
git -C build apply --ignore-whitespace --whitespace=nowarn ../../chromium.build.visionos.patch

git -C third_party/dawn apply ../../../dawn.apple.patch
# ANGLE sets this override before Tint declares its GN arguments.
sed -i '' 's/tint_build_spv_writer = true/tint_build_spv_writer = false/' build_overrides/tint.gni
cat ../dawn.gni >> BUILD.gn

exec zsh ../build_slice.sh "$1" "$2"
