#!/bin/zsh
set -e

ROOT="${0:A:h}"
APP="$ROOT/build/BloomDesk.app"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

echo "==> Compiling BloomDesk (native macOS, arm64)..."
swiftc -O -swift-version 5 \
  -target arm64-apple-macosx13.0 \
  -framework AppKit -framework SwiftUI -framework CoreGraphics -framework CoreText -framework Foundation \
  -o "$APP/Contents/MacOS/BloomDesk" \
  "$ROOT"/Sources/*.swift

cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleDevelopmentRegion</key><string>zh_CN</string>
    <key>CFBundleExecutable</key><string>BloomDesk</string>
    <key>CFBundleIdentifier</key><string>local.bloomdesk.app</string>
    <key>CFBundleInfoDictionaryVersion</key><string>6.0</string>
    <key>CFBundleName</key><string>花笺</string>
    <key>CFBundleDisplayName</key><string>花笺 BloomDesk</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.1.1</string>
    <key>CFBundleVersion</key><string>4</string>
    <key>LSMinimumSystemVersion</key><string>13.0</string>
    <key>NSHighResolutionCapable</key><true/>
    <key>LSUIElement</key><false/>
    <key>NSPrincipalClass</key><string>NSApplication</string>
</dict>
</plist>
EOF

mkdir -p "$APP/Contents/Resources/Assets/png"
cp "$ROOT"/Assets/png/*.png "$APP/Contents/Resources/Assets/png/"

if [ -f "$ROOT/build/AppIcon.icns" ]; then
  cp "$ROOT/build/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"
  /usr/libexec/PlistBuddy -c "Add :CFBundleIconFile string AppIcon" "$APP/Contents/Info.plist" 2>/dev/null || true
fi

echo "==> Done: $APP"
