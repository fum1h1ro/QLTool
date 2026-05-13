#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="QLTool"
APP_DIR="$SCRIPT_DIR/$APP_NAME.app/Contents"

echo "==> Building $APP_NAME..."
cd "$SCRIPT_DIR"
swift build -c release

echo "==> Assembling .app bundle..."
rm -rf "$SCRIPT_DIR/$APP_NAME.app"
mkdir -p "$APP_DIR/MacOS"
mkdir -p "$APP_DIR/Resources"

cp ".build/release/$APP_NAME" "$APP_DIR/MacOS/$APP_NAME"
cp "Info.plist" "$APP_DIR/Info.plist"

echo "==> Done: $SCRIPT_DIR/$APP_NAME.app"
