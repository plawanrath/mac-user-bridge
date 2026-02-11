#!/bin/bash

# setup_account.sh
# Run this script on any account where you want to use MacUserBridge.

echo "🌉 Checking MacUserBridge installation..."

APP_PATH="/Applications/MacUserBridge.app"
USER_APP_PATH="$HOME/Applications/MacUserBridge.app"

if [ -d "$APP_PATH" ]; then
    echo "✅ MacUserBridge is already installed in /Applications. You can run it directly!"
    open "$APP_PATH"
    exit 0
fi

if [ -d "$USER_APP_PATH" ]; then
    echo "✅ MacUserBridge is already installed in your ~/Applications folder. Opening it now..."
    open "$USER_APP_PATH"
    exit 0
fi

echo "⚠️ App not found. Starting installation..."

# Check if we are running from within the repo
if [ -f "./install.sh" ]; then
    ./install.sh
else
    echo "❌ install.sh not found. Please run this script from the root of the repo."
    exit 1
fi
