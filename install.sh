#!/bin/sh
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_NAME="QLTool"
INSTALL_DIR="$HOME/.local/share"
BIN_DIR="$HOME/.local/bin"
APP_SRC="$SCRIPT_DIR/$APP_NAME.app"
APP_DEST="$INSTALL_DIR/$APP_NAME.app"
SHIM="$BIN_DIR/ql"

if [ ! -d "$APP_SRC" ]; then
    echo "Error: $APP_NAME.app not found. Run build.sh first." >&2
    exit 1
fi

echo "==> Installing $APP_NAME.app to $INSTALL_DIR..."
mkdir -p "$INSTALL_DIR"
rm -rf "$APP_DEST"
cp -R "$APP_SRC" "$APP_DEST"

echo "==> Installing shim to $SHIM..."
mkdir -p "$BIN_DIR"
cat > "$SHIM" <<EOF
#!/bin/sh
exec "$APP_DEST/Contents/MacOS/$APP_NAME" "\$@"
EOF
chmod +x "$SHIM"

echo "==> Done. Use 'ql <file>' to preview files."
