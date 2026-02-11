# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

MacUserBridge is a lightweight macOS application for file sharing between local user accounts on the same machine. Built with SwiftUI, it runs on macOS 13.0+ and requires no external dependencies.

## Build Commands

```bash
swift build              # Debug build
swift build -c release   # Release build
swift run                # Build and run (development)
./install.sh             # Build, create .app bundle, install to Applications
./setup_account.sh       # Secondary account setup (checks for existing install)
```

## Architecture

**Pattern:** MVVM with SwiftUI's ObservableObject for reactive updates.

**Directory Structure:**
```
Sources/
├── MacUserBridgeApp.swift   # @main entry point, AppDelegate lifecycle
├── ContentView.swift        # Main UI: user grid, inbox display, drag-drop handling
└── Managers/
    ├── UserManager.swift    # User discovery (/Users scan), bridge directory setup
    └── TransferManager.swift # File transfer, inbox monitoring (DispatchSource)
```

**Cross-User File Transfer Strategy:**

The app uses `/Users/Shared/MacUserBridge/` as neutral ground to bypass home directory permission issues:
- Each user has: `/Users/Shared/MacUserBridge/{username}/Inbox`
- Directories are created with 777 permissions for universal access
- DispatchSourceFileSystemObject monitors inbox for real-time UI updates

**Threading Model:**
- File system monitoring runs on global dispatch queue
- UI updates dispatched to main queue
- Drag-drop file collection uses serial queue (`com.macuserbridge.fileLock`) for thread safety

## Key Components

- **UserManager.findUsers()**: Scans /Users, excludes system accounts (Shared, Guest, .localized)
- **UserManager.ensureBridgeStructure()**: Creates inbox directory hierarchy
- **TransferManager.handleDrop()**: Processes NSItemProvider from drag-drop
- **TransferManager.setupInboxMonitoring()**: Sets up file system watcher
- **TransferManager.scanInbox()**: Updates received files list

## Installation Scripts

- **install.sh**: Builds release binary, creates .app bundle with generated icons (uses sips/iconutil from resources/AppIcon_1024.png), installs to /Applications or ~/Applications
- **setup_account.sh**: For secondary users - launches existing app or runs install.sh if needed
