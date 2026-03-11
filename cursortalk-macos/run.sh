#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
INSTALL_LIB_DIR="$SCRIPT_DIR/vendor/sherpa-onnx/build-swift-macos/install/lib"
BIN="$SCRIPT_DIR/cursortalk-cli"
DEFAULT_SAMPLE="$SCRIPT_DIR/sample.aiff"

bash "$SCRIPT_DIR/build.sh"

if [[ $# -eq 0 && ! -f "$DEFAULT_SAMPLE" ]]; then
  say -o "$DEFAULT_SAMPLE" "你好，这是 CursorTalk 原生 Swift POC 测试。"
fi

export DYLD_LIBRARY_PATH="$INSTALL_LIB_DIR:${DYLD_LIBRARY_PATH:-}"
"$BIN" "$@"
