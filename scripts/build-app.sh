#!/usr/bin/env bash
set -euo pipefail

APP_NAME="RealTimeWages"
BUNDLE_ID="com.example.realtimewages"
CONFIGURATION="${1:-debug}"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="$ROOT_DIR/.build/app"
APP_DIR="$BUILD_DIR/$APP_NAME.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
RESOURCES_DIR="$CONTENTS_DIR/Resources"
ICON_SOURCE="$ROOT_DIR/Assets/AppIcon.icns"

cd "$ROOT_DIR"
swift build -c "$CONFIGURATION"

"$ROOT_DIR/scripts/generate-app-icon.sh"

mkdir -p "$MACOS_DIR" "$RESOURCES_DIR/en.lproj" "$RESOURCES_DIR/zh-Hans.lproj"
cp ".build/$CONFIGURATION/$APP_NAME" "$MACOS_DIR/$APP_NAME"
cp "$ICON_SOURCE" "$RESOURCES_DIR/AppIcon.icns"

cat > "$CONTENTS_DIR/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>$APP_NAME</string>
    <key>CFBundleIdentifier</key>
    <string>$BUNDLE_ID</string>
    <key>CFBundleName</key>
    <string>Real-Time Wages</string>
    <key>CFBundleDisplayName</key>
    <string>Real-Time Wages</string>
    <key>CFBundleIconFile</key>
    <string>AppIcon</string>
    <key>CFBundleDevelopmentRegion</key>
    <string>en</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>0.1.0</string>
    <key>CFBundleVersion</key>
    <string>1</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSRemindersUsageDescription</key>
    <string>Real-Time Wages creates reminders for goals you configure, such as saving a chosen amount after reaching an earning threshold.</string>
</dict>
</plist>
PLIST

cat > "$RESOURCES_DIR/en.lproj/InfoPlist.strings" <<'STRINGS'
CFBundleName = "Real-Time Wages";
CFBundleDisplayName = "Real-Time Wages";
NSRemindersUsageDescription = "Real-Time Wages creates reminders for goals you configure, such as saving a chosen amount after reaching an earning threshold.";
STRINGS

cat > "$RESOURCES_DIR/zh-Hans.lproj/InfoPlist.strings" <<'STRINGS'
CFBundleName = "实时工资";
CFBundleDisplayName = "实时工资";
NSRemindersUsageDescription = "实时工资会为你配置的目标创建提醒，例如在收入达到门槛后提醒你存入指定金额。";
STRINGS

echo "Built $APP_DIR"
