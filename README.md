# QLTool

A minimal macOS CLI wrapper for Quick Look — a drop-in replacement for `qlmanage` that correctly invokes `.appex`-based Quick Look Extensions.

**Why not `qlmanage`?** It doesn't support `.appex` QL Extensions (e.g. `.xlsx` previews via Office apps). QLTool uses `QLPreviewView` inside a proper Cocoa app bundle, so extensions work correctly.

## Requirements

- macOS 12+
- Swift 5.7+

## Build & Install

```sh
./build.sh    # compiles and assembles QLTool.app in the project directory
./install.sh  # copies to ~/.local/share/QLTool.app and creates ~/.local/bin/ql
```

## Usage

```sh
ql file.xlsx
ql *.pdf       # multiple files — navigate with the toolbar arrows
```

- **Space** — close the preview and exit
- **Toolbar ‹ ›** — navigate between files (shown when more than one file is given)
- **Cmd+Tab** — switch to/from QLTool like any other app

## Integration with yazi

`~/.config/yazi/yazi.toml`:

```toml
[opener]
preview = [
  { run = 'ql "$@"', orphan = true, name = "QuickLook" },
]
```

## How it works

`QLPreviewPanel` requires a Cocoa run loop and won't function from a plain CLI binary. QLTool ships as a `.app` bundle (so the run loop starts correctly) with a thin shell shim at `~/.local/bin/ql` that invokes the binary directly — no `open -a` round-trip needed.
