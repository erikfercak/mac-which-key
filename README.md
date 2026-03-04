# mac-which-key

A toy project, 100% vide-coded port of [wlr-which-key](https://github.com/maxverevkin/wlr-which-key) for macOS written in Swift.

Pops up a keyboard-driven menu overlay on a global hotkey. Define nested menus in YAML and bind keys to shell commands.

![Step 1](assets/mac-which-key-1.png)
![Step 2](assets/mac-which-key-2.png)

## Requirements

- macOS 15+
- Swift toolchain (the `justfile` uses `/opt/homebrew/opt/swift/bin/swift`)
- [`just`](https://github.com/casey/just)

## Usage

```sh
just            # build and run with ./config.yaml
just release    # release build
```

The app stays resident and shows the menu when the global hotkey is pressed (default: `ctrl+option+space`).

## Configuration

Edit `config.yaml` to set the hotkey, styling, and the menu tree. Each menu entry has a `key` and either a `cmd` to run or a nested `submenu`. See the included `config.yaml` for an example.
