# winctl

A minimal macOS window manager written in Zig. Query running windows and spawn new ones, using Objective-C runtime directly via [`zig-objc`](https://github.com/mitchellh/zig-objc) and CoreGraphics.

## Requirements

- Zig 0.15.2
- macOS (uses Cocoa, CoreGraphics, CoreFoundation frameworks)

## Build

```sh
zig build
```

## Usage

```sh
./zig-out/bin/winctl <command> [options]
```

### Commands

#### `list`

List all on-screen windows (excluding system UI):

```sh
./zig-out/bin/winctl list
```

Output format: `WID  PID=N  WxH  X,Y  [AppName] WindowTitle`

```
12621  pid=30099   1728x1083  0,34  [Code] 
   62  pid=1585    1728x1083  1726,1053  [Spotify] 
```

#### `create`

Create a new window with optional parameters:

```sh
./zig-out/bin/winctl create [options]
```

| Flag | Description | Default |
|------|-------------|----------|
| `-t, --title <str>` | Window title | `winctl` |
| `-W, --width <f64>` | Width in points | `800` |
| `-H, --height <f64>` | Height in points | `600` |
| `-x, --x <f64>` | X position | `0` |
| `-y, --y <f64>` | Y position | `0` |

**Examples:**

```sh
# Default 800x600 window
./zig-out/bin/winctl create

# Custom title and size
./zig-out/bin/winctl create --title "Editor" --width 1024 --height 768

# Positioned window
./zig-out/bin/winctl create --x 400 --y 200 --width 400 --height 300
```

The process exits when the window is closed.

## Project Structure

```
src/
  window.zig   — library: list(), create() functions
  main.zig     — CLI: subcommand dispatch
build.zig      — build script
build.zig.zon  — dependencies
```

## Library Usage

`window` is exposed as a named module. To use it from another Zig project:

```zig
const win = @import("window");

try win.list();  // prints to stdout

win.create(.{
    .title = "Hello",
    .width = 800,
    .height = 600,
    .x = 0,
    .y = 0,
});
```

All `create` fields are optional — `win.create(.{})` gives you an 800×600 window titled `winctl`.

## Dependencies

- [`mitchellh/zig-objc`](https://github.com/mitchellh/zig-objc) — ObjC runtime bindings
- [`Hejsil/zig-clap 0.11.0`](https://github.com/Hejsil/zig-clap) — CLI argument parsing
