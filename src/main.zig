const std = @import("std");
const clap = @import("clap");
const win = @import("window");

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    const params = comptime clap.parseParamsComptime(
        \\-h, --help           Display this help and exit.
        \\-t, --title <str>    Window title (default: window-zig).
        \\-W, --width <f64>    Window width in points (default: 800).
        \\-H, --height <f64>   Window height in points (default: 600).
        \\-x, --x <f64>        Window x position (default: 0).
        \\-y, --y <f64>        Window y position (default: 0).
        \\
    );

    var diag = clap.Diagnostic{};
    var res = clap.parse(clap.Help, &params, clap.parsers.default, .{
        .diagnostic = &diag,
        .allocator = allocator,
    }) catch |err| {
        diag.reportToFile(.stderr(), err) catch {};
        return err;
    };
    defer res.deinit();

    if (res.args.help != 0)
        return clap.helpToFile(.stderr(), clap.Help, &params, .{});

    const title = try allocator.dupeZ(u8, res.args.title orelse "window-zig");
    defer allocator.free(title);
    const width = res.args.width orelse 800.0;
    const height = res.args.height orelse 600.0;

    win.open(.{
        .title = title,
        .width = width,
        .height = height,
        .x = res.args.x orelse 0,
        .y = res.args.y orelse 0,
    });
}
