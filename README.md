# Low RAM Awake

**Keep your Mac awake from the menu bar, in ~9 MB of RAM.**

A minimal alternative to keep-awake apps: pick a duration and your Mac won't go to sleep until it's over.

| | RAM |
|---|---|
| **Low RAM Awake** | **~9 MB** |

## Features

- ☕ Cup icon in the menu bar (filled while active), with the time left next to it
- ⏱️ 30 minutes, 1, 2 or 4 hours, or no limit
- 🖥️ Option "Let the display sleep": keeps the system awake but lets the screen turn off
- ⌨️ From the terminal: `open MiniAwake.app --args --minuti 60` (`0` = no limit)
- 🪶 Menu bar only, no Dock icon, zero dependencies, one Swift file

## How it works

It uses a native power management assertion (`IOPMAssertionCreateWithName`), the same mechanism as the built-in `caffeinate` command, without spawning any process. If the app quits or crashes, macOS releases the assertion automatically, so your Mac never stays awake by mistake.

You can check it with `pmset -g assertions`.

## Download

Prefer not to build it? Download `MiniAwake.zip` from the [latest release](https://github.com/GiuseppeSavoia/low-ram-awake/releases/latest), unzip it and move `MiniAwake.app` to Applications.

The app is not notarized by Apple, so the first time macOS blocks it: open **System Settings → Privacy & Security**, scroll down and click **Open Anyway**. Building from source (below) avoids this.

## Install

Requires macOS 13+ on Apple Silicon and the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/GiuseppeSavoia/low-ram-awake.git
cd low-ram-awake
./build.sh
open build/MiniAwake.app
```

The interface is in Italian.

## See also

- [Low RAM Clip](https://github.com/GiuseppeSavoia/low-ram-clip) · [Low RAM Monitor](https://github.com/GiuseppeSavoia/low-ram-monitor) · [Low RAM Note](https://github.com/GiuseppeSavoia/low-ram-note) · [Low RAM X](https://github.com/GiuseppeSavoia/low-ram-x)

## License

MIT
