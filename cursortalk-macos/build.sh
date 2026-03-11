#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SHERPA_DIR="$SCRIPT_DIR/vendor/sherpa-onnx"
BUILD_DIR="$SHERPA_DIR/build-swift-macos"
INSTALL_INCLUDE_DIR="$BUILD_DIR/install/include"
INSTALL_LIB_DIR="$BUILD_DIR/install/lib"
SWIFT_EXAMPLES_DIR="$SHERPA_DIR/swift-api-examples"
OUTPUT="$SCRIPT_DIR/cursortalk-cli"
LOCAL_BUILD_DIR="$SCRIPT_DIR/.build"
SCRIPT_HASH="$(printf '%s' "$SCRIPT_DIR" | shasum -a 256 | cut -c1-12)"
CLANG_CACHE_DIR="$LOCAL_BUILD_DIR/clang-module-cache-$SCRIPT_HASH"

mkdir -p "$CLANG_CACHE_DIR"

if [[ ! -d "$SHERPA_DIR" ]]; then
  echo "Missing sherpa-onnx source at: $SHERPA_DIR"
  echo "Rebuild the vendored native dependencies first."
  exit 1
fi

if [[ ! -d "$INSTALL_INCLUDE_DIR" || ! -d "$INSTALL_LIB_DIR" ]]; then
  echo "sherpa-onnx macOS Swift libs not built yet. Building now..."
  (
    cd "$SHERPA_DIR"
    bash build-swift-macos.sh
  )
fi

swiftc \
  -lc++ \
  -Xcc "-fmodules-cache-path=$CLANG_CACHE_DIR" \
  -I "$INSTALL_INCLUDE_DIR" \
  -import-objc-header "$SWIFT_EXAMPLES_DIR/SherpaOnnx-Bridging-Header.h" \
  "$SCRIPT_DIR/decode-sensevoice.swift" \
  "$SWIFT_EXAMPLES_DIR/SherpaOnnx.swift" \
  -L "$INSTALL_LIB_DIR" \
  -l sherpa-onnx \
  -l onnxruntime \
  -o "$OUTPUT"

strip "$OUTPUT" || true

echo "Built: $OUTPUT"
