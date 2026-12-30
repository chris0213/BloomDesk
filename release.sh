#!/bin/zsh
# 生成花笺 BloomDesk macOS 通用安装包（arm64 + x86_64）
# 用法: ./release.sh [版本号]   默认 1.1.2
set -e

ROOT="${0:A:h}"
VERSION="${1:-1.1.2}"
APP="$ROOT/build/BloomDesk.app"
BIN="$APP/Contents/MacOS/BloomDesk"
DIST="$ROOT/dist"
STAGE="$DIST/dmg-stage"
DMG="$DIST/BloomDesk-$VERSION-universal.dmg"

cd "$ROOT"

echo "==> [1/6] Release 编译（arm64 主包 + 资源）"
./build.sh

echo "==> [2/6] 编译 x86_64 切片"
swiftc -O -swift-version 5 \
  -target x86_64-apple-macosx13.0 \
  -framework AppKit -framework SwiftUI -framework CoreGraphics -framework CoreText -framework Foundation \
  -o "$ROOT/build/BloomDesk.x86_64" \
  "$ROOT"/Sources/*.swift 2>/tmp/x86build.log || { cat /tmp/x86build.log; exit 1; }

echo "==> [3/6] 合成 Universal 二进制"
lipo -create "$BIN" "$ROOT/build/BloomDesk.x86_64" -output "$BIN.universal"
mv "$BIN.universal" "$BIN"
rm -f "$ROOT/build/BloomDesk.x86_64"
file "$BIN"

echo "==> [4/6] Ad-hoc 签名（本机/分发内使用；未做 Apple 公证）"
codesign --force --deep --sign - "$APP"
codesign -dv "$APP" 2>&1 | grep -E "Identifier|Format|Signature" || true

echo "==> [5/6] 组装 DMG（App + Applications 快捷方式）"
rm -rf "$STAGE" "$DMG"
mkdir -p "$STAGE"
cp -R "$APP" "$STAGE/BloomDesk.app"
ln -s /Applications "$STAGE/Applications"
mkdir -p "$DIST"
hdiutil create -volname "花笺 BloomDesk" -srcfolder "$STAGE" \
  -fs HFS+ -format UDZO -imagekey zlib-level=9 "$DMG"
rm -rf "$STAGE"

echo "==> [6/6] 校验 DMG"
hdiutil verify "$DMG" | tail -2
ls -lh "$DMG"
echo "==> Done: $DMG"
