#!/usr/bin/env bash
# Builds dist/ClotVNC-x86_64.AppImage from the compiled binary and bundled assets.
set -euo pipefail

ROOT=$(cd "$(dirname "$0")/.." && pwd)
DIST="$ROOT/dist"
APPDIR="$DIST/ClotVNC.AppDir"
APPIMAGETOOL="${APPIMAGETOOL:-$HOME/.local/bin/appimagetool}"
WGPU_LIB="${WGPU_LIB:-$HOME/.local/wgpu-prefix/lib/libwgpu_native.so}"

[ -x "$ROOT/ClotVNC" ] || { echo "missing binary: $ROOT/ClotVNC (run blood build first)" >&2; exit 1; }
[ -f "$WGPU_LIB" ] || { echo "missing $WGPU_LIB" >&2; exit 1; }
[ -x "$APPIMAGETOOL" ] || { echo "missing $APPIMAGETOOL" >&2; exit 1; }

rm -rf "$APPDIR"
mkdir -p "$APPDIR/usr/bin" "$APPDIR/usr/lib" \
    "$APPDIR/usr/share/clotvnc/fonts" \
    "$APPDIR/usr/share/applications" \
    "$APPDIR/usr/share/icons/hicolor/256x256/apps"

cp "$ROOT/ClotVNC" "$APPDIR/usr/bin/ClotVNC"
strip "$APPDIR/usr/bin/ClotVNC" 2>/dev/null || true
cp "$WGPU_LIB" "$APPDIR/usr/lib/libwgpu_native.so"
cp "$ROOT/assets/fonts"/*.ttf "$APPDIR/usr/share/clotvnc/fonts/"
cp "$ROOT/assets/logo.rgba" "$APPDIR/usr/share/clotvnc/logo.rgba"
cp "$ROOT/assets/clotvnc.png" "$APPDIR/clotvnc.png"
cp "$ROOT/assets/clotvnc.png" "$APPDIR/usr/share/icons/hicolor/256x256/apps/clotvnc.png"
cp "$ROOT/packaging/clotvnc.desktop" "$APPDIR/clotvnc.desktop"
cp "$ROOT/packaging/clotvnc.desktop" "$APPDIR/usr/share/applications/clotvnc.desktop"
cp "$ROOT/packaging/clotvnc-loader" "$APPDIR/AppRun"
cp "$ROOT/packaging/clotvnc-loader" "$APPDIR/usr/bin/clotvnc-loader"
chmod +x "$APPDIR/AppRun" "$APPDIR/usr/bin/clotvnc-loader" "$APPDIR/usr/bin/ClotVNC"

if command -v desktop-file-validate >/dev/null 2>&1; then
    desktop-file-validate "$APPDIR/clotvnc.desktop"
fi

OUT="$DIST/ClotVNC-x86_64.AppImage"
rm -f "$OUT"
ARCH=x86_64 "$APPIMAGETOOL" --no-appstream "$APPDIR" "$OUT"
chmod +x "$OUT"
echo "built $OUT"
