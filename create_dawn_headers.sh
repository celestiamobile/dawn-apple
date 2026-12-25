#!/bin/zsh
set -e
generated="$1/gen/third_party/dawn/include"
for header in "$generated"/dawn/{webgpu,webgpu_cpp,webgpu_cpp_print,dawn_version}.h \
              "$generated/webgpu/webgpu_cpp_chained_struct.h" \
              third_party/dawn/include/webgpu/webgpu_enum_class_bitmasks.h; do
  sed -E 's@#include "(dawn|webgpu)/([^"]+)"@#include <libDawn/\2>@' \
    "$header" > "$2/${header:t}"
done
