#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SHERPA_DIR="$SCRIPT_DIR/vendor/sherpa-onnx"
BUILD_DIR="$SHERPA_DIR/build-swift-macos"
INSTALL_INCLUDE_DIR="$BUILD_DIR/install/include"
INSTALL_LIB_DIR="$BUILD_DIR/install/lib"
SWIFT_EXAMPLES_DIR="$SHERPA_DIR/swift-api-examples"
DIST_DIR="$SCRIPT_DIR/dist"
APP_NAME="CursorTalk.app"
APP_DIR="$DIST_DIR/$APP_NAME"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
LOCAL_BUILD_DIR="$SCRIPT_DIR/.build"
SCRIPT_HASH="$(printf '%s' "$SCRIPT_DIR" | shasum -a 256 | cut -c1-12)"
CLANG_CACHE_DIR="$LOCAL_BUILD_DIR/clang-module-cache-$SCRIPT_HASH"
MODEL_DIR="$SCRIPT_DIR/Resources/Model"
MODEL_FILE="$MODEL_DIR/model.int8.onnx"
TOKENS_FILE="$MODEL_DIR/tokens.txt"
SAMPLE_FILE="$SCRIPT_DIR/sample.aiff"
APP_BIN="$MACOS_DIR/CursorTalk"
ICONSET_DIR="$SCRIPT_DIR/Resources/AppIcon.iconset"
MENU_BAR_ICON_SOURCE="$ICONSET_DIR/menubar.png"
MENU_BAR_ICON_DEST="$RESOURCES_DIR/MenuBarIcon.png"
APP_ICON_SOURCE="$ICONSET_DIR/icon_512x512@2x.png"
SOURCE_FILES=(
  "$SCRIPT_DIR/Sources/Support/AudioBuffer+Array.swift"
  "$SCRIPT_DIR/Sources/Support/Permissions.swift"
  "$SCRIPT_DIR/Sources/Support/FourCharCode.swift"
  "$SCRIPT_DIR/Sources/Support/Hotkey.swift"
  "$SCRIPT_DIR/Sources/Commerce/LicenseManager.swift"
  "$SCRIPT_DIR/Sources/Core/NativePocEngine.swift"
  "$SCRIPT_DIR/Sources/Core/AudioCaptureManager.swift"
  "$SCRIPT_DIR/Sources/Core/SoundFeedback.swift"
  "$SCRIPT_DIR/Sources/Core/TextInserter.swift"
  "$SCRIPT_DIR/Sources/Core/HotkeyManager.swift"
  "$SCRIPT_DIR/Sources/UI/ShortcutRecorderField.swift"
  "$SCRIPT_DIR/Sources/UI/ShortcutRecorderRepresentable.swift"
  "$SCRIPT_DIR/Sources/UI/NativeAppModel.swift"
  "$SCRIPT_DIR/Sources/UI/OnboardingView.swift"
  "$SCRIPT_DIR/Sources/UI/NativeRootView.swift"
  "$SCRIPT_DIR/Sources/UI/NativePocViewController.swift"
  "$SCRIPT_DIR/Sources/App/NativePocAppDelegate.swift"
  "$SCRIPT_DIR/Sources/App/StatusBarController.swift"
  "$SCRIPT_DIR/Sources/App/main.swift"
)

mkdir -p "$CLANG_CACHE_DIR" "$DIST_DIR" "$MACOS_DIR" "$RESOURCES_DIR"

if [[ ! -d "$SHERPA_DIR" ]]; then
  echo "Missing sherpa-onnx vendor directory at $SHERPA_DIR" >&2
  exit 1
fi

if [[ ! -d "$INSTALL_INCLUDE_DIR" || ! -d "$INSTALL_LIB_DIR" ]]; then
  (
    cd "$SHERPA_DIR"
    bash build-swift-macos.sh
  )
fi

if [[ ! -f "$SAMPLE_FILE" ]]; then
  say -o "$SAMPLE_FILE" "你好，这是 CursorTalk 原生 Swift POC 测试。"
fi

cp "$SCRIPT_DIR/Info.plist" "$CONTENTS_DIR/Info.plist"
cp "$MODEL_FILE" "$RESOURCES_DIR/model.int8.onnx"
cp "$TOKENS_FILE" "$RESOURCES_DIR/tokens.txt"
cp "$SAMPLE_FILE" "$RESOURCES_DIR/sample.aiff"
if [[ -d "$ICONSET_DIR" ]]; then
  if [[ -f "$MENU_BAR_ICON_SOURCE" ]]; then
    cp "$MENU_BAR_ICON_SOURCE" "$MENU_BAR_ICON_DEST"
  fi
  cp "$APP_ICON_SOURCE" "$RESOURCES_DIR/AppIcon.png"
fi

swiftc \
  -framework AppKit \
  -framework AVFoundation \
  -framework Carbon \
  -framework ApplicationServices \
  -framework Combine \
  -framework SwiftUI \
  -framework UniformTypeIdentifiers \
  -lc++ \
  -Xcc "-fmodules-cache-path=$CLANG_CACHE_DIR" \
  -I "$INSTALL_INCLUDE_DIR" \
  -import-objc-header "$SWIFT_EXAMPLES_DIR/SherpaOnnx-Bridging-Header.h" \
  "${SOURCE_FILES[@]}" \
  "$SWIFT_EXAMPLES_DIR/SherpaOnnx.swift" \
  -L "$INSTALL_LIB_DIR" \
  -l sherpa-onnx \
  -l onnxruntime \
  -o "$APP_BIN"

strip "$APP_BIN" || true

if [[ -f "$RESOURCES_DIR/AppIcon.png" ]]; then
  mkdir -p "$CLANG_CACHE_DIR/swift"
  APP_DIR_ENV="$APP_DIR" APP_ICON_ENV="$RESOURCES_DIR/AppIcon.png" xcrun swift -module-cache-path "$CLANG_CACHE_DIR/swift" - <<'SWIFT'
import AppKit
import Foundation

let appPath = ProcessInfo.processInfo.environment["APP_DIR_ENV"]!
let iconPath = ProcessInfo.processInfo.environment["APP_ICON_ENV"]!
if let image = NSImage(contentsOfFile: iconPath) {
  _ = NSWorkspace.shared.setIcon(image, forFile: appPath, options: [])
}
SWIFT
fi

echo "Built app: $APP_DIR"
