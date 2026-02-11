#!/bin/bash
set -e

# MacUserBridge Install Script
# Usage: ./install.sh

echo "🌉 Installing MacUserBridge..."

# 1. Build the project
echo "🔨 Building project..."
swift build -c release

# 2. Set up App Bundle structure
APP_NAME="MacUserBridge"
APP_DIR="$APP_NAME.app"
CONTENTS="$APP_DIR/Contents"
MACOS="$CONTENTS/MacOS"
RESOURCES="$CONTENTS/Resources"

# Remove existing build artifact if any
rm -rf "$APP_DIR"

echo "📦 Creating App Bundle..."
mkdir -p "$MACOS"
mkdir -p "$RESOURCES"

# Copy binary
cp ".build/release/$APP_NAME" "$MACOS/"

# Copy Info.plist
cp "Info.plist" "$CONTENTS/"

# 3. Create Icons
ICON_SOURCE="resources/AppIcon_1024.png"
if [ -f "$ICON_SOURCE" ]; then
    echo "🎨 Generating App Icons..."
    ICONSET_DIR="MacUserBridge.iconset"
    rm -rf "$ICONSET_DIR"
    mkdir -p "$ICONSET_DIR"

    # Helper function to resize
    resize_icon() {
        local size=$1
        local name=$2
        sips -z $size $size -s format png "$ICON_SOURCE" --out "$ICONSET_DIR/$name" > /dev/null
    }

    resize_icon 16 "icon_16x16.png"
    resize_icon 32 "icon_16x16@2x.png"
    resize_icon 32 "icon_32x32.png"
    resize_icon 64 "icon_32x32@2x.png"
    resize_icon 128 "icon_128x128.png"
    resize_icon 256 "icon_128x128@2x.png"
    resize_icon 256 "icon_256x256.png"
    resize_icon 512 "icon_256x256@2x.png"
    resize_icon 512 "icon_512x512.png"
    resize_icon 1024 "icon_512x512@2x.png"

    iconutil -c icns "$ICONSET_DIR" -o "$RESOURCES/AppIcon.icns"
    rm -rf "$ICONSET_DIR"
else
    echo "⚠️  Icon source not found at $ICON_SOURCE. Using default icon."
fi

# 4. Install
# Check if /Applications is writable (e.g. user has admin rights and script run with sudo, or permissible)
# Usually /Applications is root owned. `install` command can handle it or just use cp.
# We will default to ~/Applications for safety if sudo is not active, but users can use sudo.

INSTALL_PATH=""
if [ -w "/Applications" ]; then
    INSTALL_PATH="/Applications"
else
    INSTALL_PATH="$HOME/Applications"
    mkdir -p "$INSTALL_PATH"
fi

echo "🚀 Installing to $INSTALL_PATH..."

# Remove previous version
if [ -d "$INSTALL_PATH/$APP_DIR" ]; then
    rm -rf "$INSTALL_PATH/$APP_DIR"
fi

mv "$APP_DIR" "$INSTALL_PATH/"

echo "✅ Installation Complete!"
echo "You can find MacUserBridge in $INSTALL_PATH"
open -R "$INSTALL_PATH/$APP_DIR"

# Also try to copy this script to the install location or just leave it in repo?
# The user wants "script in the repo which I should be able to run in the other account"
# The repo is in Documents. Other users might not have read access to my Documents!
# Ideally, we should suggest copying the repo or the app.
# But for "other account setup", if the repo is in a Shared location, they can run install.sh.
# The user said: "Its fine if in the inial setup the app asks for the folder... other 2 accounts in the app."

