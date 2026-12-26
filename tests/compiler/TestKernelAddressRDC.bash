#!/bin/bash
set -eu

HIPCC="@CMAKE_BINARY_DIR@/bin/hipcc"
OUT="@CMAKE_CURRENT_BINARY_DIR@/@TEST_NAME@.d"
mkdir -p "$OUT"
"$HIPCC" -std=c++17 -fgpu-rdc -c "@CMAKE_CURRENT_SOURCE_DIR@/@TEST_NAME@.hip" \
  -o "$OUT/kernel.o"
"$HIPCC" -fgpu-rdc "$OUT/kernel.o" -o "$OUT/kernel"
"$OUT/kernel"
