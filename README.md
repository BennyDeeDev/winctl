# window-zig

A minimal macOS window spawner written in Zig, using the Objective-C runtime directly via [`zig-objc`](https://github.com/mitchellh/zig-objc).

## Requirements

- Zig 0.15.2
- macOS (uses Cocoa framework)

## Build

```sh
zig build
```

## Usage

```sh
./zig-out/bin/window-zig [options]
```

| Flag | Description | Default |
|------|-------------|---------|
| `-t, --title <str>` | Window title | `window-zig` |
| `-W, --width <f64>` | Width in points | `800` |
| `-H, --height <f64>` | Height in points | `600` |
| `-x, --x <f64>` | X position | `0` |
| `-y, --y <f64>` | Y position | `0` |
| `-h, --help` | Print help | |

**Examples:**

```sh
# Default 800x600 window
./zig-out/bin/window-zig

# Custom title and size
./zig-out/bin/window-zig --title "My Window" --width 1024 --height 768

# Positioned window
./zig-out/bin/window-zig --x 400 --y 200 --width 400 --height 300
```

The process exits when the window is closed.

## Project Structure

```
src/
  window.zig   — library: OpenOptions + open() function
  main.zig     — CLI: parses flags, calls win.open()
build.zig      — build script
build.zig.zon  — dependencies
```

## Library Usage

`window` is exposed as a named module. To use it from another Zig project, add it to your `build.zig`:

```zig
const window_mod = b.addModule("window", .{
    .root_source_file = b.path("path/to/window.zig"),
});
window_mod.addImport("objc", objc_dep);
window_mod.linkFramework("Cocoa", .{});
exe.root_module.addImport("window", window_mod);
```

Then in your code:

```zig
const win = @import("window");

win.open(.{
    .title = "Hello",
    .width = 800,
    .height = 600,
    .x = 0,
    .y = 0,
});
```

All fields are optional — `win.open(.{})` gives you an 800×600 window titled `window-zig`.

## Dependencies

- [`mitchellh/zig-objc`](https://github.com/mitchellh/zig-objc) — ObjC runtime bindings
- [`Hejsil/zig-clap 0.11.0`](https://github.com/Hejsil/zig-clap) — CLI argument parsing
