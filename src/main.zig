const std = @import("std");
const clap = @import("clap");
const win = @import("window");

const usage =
    \\Usage: winctl <command> [options]
    \\
    \\Commands:
    \\  list              List all windows
    \\  create            Create a new window
    \\
    \\Options for create:
    \\  -t, --title <str>    Window title (default: winctl)
    \\  -W, --width <f64>    Window width in points (default: 800)
    \\  -H, --height <f64>   Window height in points (default: 600)
    \\  -x, --x <f64>        Window x position (default: 0)
    \\  -y, --y <f64>        Window y position (default: 0)
    \\
;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    var args = try std.process.argsWithAllocator(allocator);
    defer args.deinit();
    _ = args.next(); // skip exe name

    const subcommand = args.next() orelse {
        std.debug.print(usage, .{});
        return;
    };

    if (std.mem.eql(u8, subcommand, "list")) {
        try win.list();
    } else if (std.mem.eql(u8, subcommand, "create")) {
        const params = comptime clap.parseParamsComptime(
            \\-h, --help           Display this help and exit.
            \\-t, --title <str>    Window title (default: winctl).
            \\-W, --width <f64>    Window width in points (default: 800).
            \\-H, --height <f64>   Window height in points (default: 600).
            \\-x, --x <f64>        Window x position (default: 0).
            \\-y, --y <f64>        Window y position (default: 0).
            \\
        );
        var diag = clap.Diagnostic{};
        var res = clap.parseEx(clap.Help, &params, clap.parsers.default, &args, .{
            .diagnostic = &diag,
            .allocator = allocator,
        }) catch |err| {
            diag.reportToFile(.stderr(), err) catch {};
            return err;
        };
        defer res.deinit();

        if (res.args.help != 0)
            return clap.helpToFile(.stderr(), clap.Help, &params, .{});

        const title = try allocator.dupeZ(u8, res.args.title orelse "winctl");
        defer allocator.free(title);

        win.create(.{
            .title = title,
            .width = res.args.width orelse 800.0,
            .height = res.args.height orelse 600.0,
            .x = res.args.x orelse 0,
            .y = res.args.y orelse 0,
        });
    } else {
        std.debug.print("Unknown command: {s}\n\n", .{subcommand});
        std.debug.print(usage, .{});
        std.process.exit(1);
    }
}
