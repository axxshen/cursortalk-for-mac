#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
DIST_DIR="$SCRIPT_DIR/dist"
APP_PATH="$DIST_DIR/CursorTalk.app"
DMG_PATH="$DIST_DIR/CursorTalk.dmg"
STAGE_DIR="$DIST_DIR/dmg-root"

bash "$SCRIPT_DIR/build-app.sh"

rm -f "$DMG_PATH"
rm -rf "$STAGE_DIR"
mkdir -p "$STAGE_DIR"
cp -R "$APP_PATH" "$STAGE_DIR/"
ln -s /Applications "$STAGE_DIR/Applications"
hdiutil create \
  -volname "CursorTalk" \
  -srcfolder "$STAGE_DIR" \
  -ov \
  -format UDZO \
  "$DMG_PATH"

rm -rf "$STAGE_DIR"

echo "Built dmg: $DMG_PATH"
