# CmdPlayPause

Double-tap either **Command** key to play or pause whatever is playing.

Each tap, and the gap between them, must be under 0.3 seconds. Shortcuts such as Cmd+C followed by Cmd+V do not count, and neither do long holds.

## Install with Homebrew

```bash
brew install NoahArram/tap/cmd-play-pause
```

```bash
brew services start cmd-play-pause
```

This builds from source, so you need the Command Line Tools. Then allow it under Accessibility (see below). After a `brew upgrade` you may need to remove it from that list and allow it again. To remove it, run `brew services stop cmd-play-pause` and then `brew uninstall cmd-play-pause`.

Use Homebrew or the script below, not both, or the tool runs twice.

## Install from source

Tested on macOS 27.0.1 on Apple silicon; other versions are untested. Needs the Command Line Tools (`xcode-select --install`), and [Homebrew](https://brew.sh) (the installer adds [media-control](https://github.com/ungive/media-control)).

```bash
git clone https://github.com/NoahArram/cmd-play-pause.git
```

```bash
./cmd-play-pause/install.sh
```

The script builds from source, runs the tests (where there are any), installs, and starts it at login.

## Permission

**System Settings → Privacy & Security → Accessibility → CmdPlayPause.** It starts working as soon as you allow it.

The installer signs with your `Apple Development` certificate if you have one (or set `IDENTITY`). Without one it signs ad-hoc, and macOS may ask you to grant the permission again after a rebuild.


## Limits

- macOS can use a double press of Command for Siri. If Siri appears, change its shortcut in **System Settings → Apple Intelligence & Siri**.
- Some apps refuse the play/pause command. The reason is logged to `~/Library/Logs/CmdPlayPause.log`.
- It sends the command through `media-control` rather than faking the Play key, so other tools that intercept that key do not get in the way.

## Uninstall

```bash
./cmd-play-pause/uninstall.sh
```

## Files

- `DoubleTap.swift`: the tap rules, with tests in `test.swift`
- `main.swift`: the event tap

## License

[MIT](LICENSE)
