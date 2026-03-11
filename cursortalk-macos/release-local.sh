#!/usr/bin/env bash

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_DIR="$(cd "$SCRIPT_DIR/.." && pwd)"
INFO_PLIST="$SCRIPT_DIR/Info.plist"
DMG_PATH="$SCRIPT_DIR/dist/CursorTalk.dmg"
TAG_NAME="${1:-}"

usage() {
  cat <<'EOF'
Usage:
  bash cursortalk-macos/release-local.sh <tag>

Examples:
  bash cursortalk-macos/release-local.sh v0.2.0
  bash cursortalk-macos/release-local.sh v0.2.0-beta.3
EOF
}

if [[ -z "$TAG_NAME" ]]; then
  usage
  exit 1
fi

if [[ ! "$TAG_NAME" =~ ^v[0-9]+\.[0-9]+\.[0-9]+(-[A-Za-z0-9.]+)?$ ]]; then
  echo "Invalid tag format: $TAG_NAME" >&2
  echo "Expected formats such as v0.2.0 or v0.2.0-beta.3" >&2
  exit 1
fi

if ! command -v gh >/dev/null 2>&1; then
  echo "Missing GitHub CLI: gh" >&2
  exit 1
fi

if [[ ! -x /usr/libexec/PlistBuddy ]]; then
  echo "Missing /usr/libexec/PlistBuddy" >&2
  exit 1
fi

cd "$REPO_DIR"

CURRENT_BRANCH="$(git branch --show-current)"
if [[ "$CURRENT_BRANCH" != "main" ]]; then
  echo "Releases must be created from the main branch. Current branch: $CURRENT_BRANCH" >&2
  exit 1
fi

DIRTY_STATUS="$(git status --short | grep -v '^[ MARCUD?!]*cursortalk-macos/\.DS_Store$' || true)"
if [[ -n "$DIRTY_STATUS" ]]; then
  echo "Working tree must be clean before releasing." >&2
  echo "$DIRTY_STATUS" >&2
  exit 1
fi

git fetch origin main --tags

LOCAL_MAIN_SHA="$(git rev-parse HEAD)"
REMOTE_MAIN_SHA="$(git rev-parse origin/main)"
if [[ "$LOCAL_MAIN_SHA" != "$REMOTE_MAIN_SHA" ]]; then
  echo "Local main is not synced with origin/main." >&2
  echo "Run: git pull origin main" >&2
  exit 1
fi

APP_VERSION="$(/usr/libexec/PlistBuddy -c 'Print CFBundleShortVersionString' "$INFO_PLIST")"
if [[ "$TAG_NAME" != "v$APP_VERSION" && "$TAG_NAME" != "v$APP_VERSION"-* ]]; then
  echo "Tag $TAG_NAME does not match Info.plist version $APP_VERSION." >&2
  exit 1
fi

echo "Building DMG locally for $TAG_NAME"
bash "$SCRIPT_DIR/build-dmg.sh"

if [[ ! -f "$DMG_PATH" ]]; then
  echo "Expected DMG not found at $DMG_PATH" >&2
  exit 1
fi

if git rev-parse "$TAG_NAME" >/dev/null 2>&1; then
  TAG_SHA="$(git rev-list -n 1 "$TAG_NAME")"
  if [[ "$TAG_SHA" != "$LOCAL_MAIN_SHA" ]]; then
    echo "Existing local tag $TAG_NAME points to $TAG_SHA, not $LOCAL_MAIN_SHA." >&2
    exit 1
  fi
else
  git tag -a "$TAG_NAME" -m "$TAG_NAME"
fi

git push origin main
git push origin "$TAG_NAME"

release_args=()
if [[ "$TAG_NAME" == *"-alpha"* || "$TAG_NAME" == *"-beta"* || "$TAG_NAME" == *"-rc"* ]]; then
  release_args+=(--prerelease --latest=false)
fi

if gh release view "$TAG_NAME" >/dev/null 2>&1; then
  gh release upload "$TAG_NAME" "$DMG_PATH" --clobber
else
  gh release create "$TAG_NAME" "$DMG_PATH" \
    --title "$TAG_NAME" \
    --generate-notes \
    "${release_args[@]}"
fi

echo "Published release: $TAG_NAME"
