# MacUserBridge

A lightweight, open-source macOS application for seamless file sharing between local user accounts on the same machine.

## Features

- **Local User Discovery**: Automatically detects other user accounts on the Mac.
- **Drag & Drop**: Simply drag files onto a user's avatar to send them files.
- **No Cloud Required**: Works entirely offline using local filesystem permissions.
- **Privacy Focused**: No additional logins or accounts required.
- **Zero Configuration**: Uses `/Users/Shared` for instant connectivity.

## One-Step Setup

### For the First User (You)
Open Terminal in the project folder and run:

```bash
./install.sh
```

This will build the app and install it to `/Applications` (if accessible) or `~/Applications`.
Once installed, open "MacUserBridge" from your Applications folder or Spotlight.

### For Other Accounts (e.g., Account B)
1. Log in to the other account.
2. If the app was installed to `/Applications` by an admin, you can already see it! Just search for "MacUserBridge".
3. If not, navigate to this repository (e.g. via `/Users/Shared`) and run:

```bash
./setup_account.sh
```

This will check for the app and install it for your user if necessary.

## Architecture

The application uses a shared directory strategy to bypass complex permission issues involved with writing directly to other users' home folders.

- **Shared Root**: `/Users/Shared/MacUserBridge/`
- **User Inbox**: `/Users/Shared/MacUserBridge/{username}/Inbox`

### How it works:
1. When launched, the app ensures `Inbox` exists for the current user and sets permissions to `777` (writeable by everyone).
2. It detects other users by scanning `/Users` (excluding system accounts).
3. Dropping a file onto a user triggers a copy operation to their `Inbox`.
4. The recipient app monitors their `Inbox` and updates the UI in real-time.

## Development

You can build and run directly from the command line:

```bash
swift run
```

## License

MIT License
