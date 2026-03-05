const std = @import("std");
const objc = @import("objc");

const cg = @cImport({
    @cInclude("CoreFoundation/CoreFoundation.h");
    @cInclude("CoreGraphics/CGWindow.h");
    @cInclude("CoreGraphics/CGGeometry.h");
});

// winctl list — prints all on-screen windows to stdout
pub fn list() !void {
    const arr = cg.CGWindowListCopyWindowInfo(cg.kCGWindowListOptionOnScreenOnly, cg.kCGNullWindowID) orelse return;
    defer cg.CFRelease(arr);

    const stdout = std.fs.File.stdout();
    const count = cg.CFArrayGetCount(arr);
    var line_buf: [2048]u8 = undefined;

    var i: cg.CFIndex = 0;
    while (i < count) : (i += 1) {
        const dict: cg.CFDictionaryRef = @ptrCast(cg.CFArrayGetValueAtIndex(arr, i) orelse continue);

        // layer — skip non-normal windows (menu bar extras, overlays, etc.)
        const layer_num: cg.CFNumberRef = @ptrCast(cg.CFDictionaryGetValue(dict, cg.kCGWindowLayer) orelse continue);
        var layer: i32 = 0;
        _ = cg.CFNumberGetValue(layer_num, cg.kCFNumberSInt32Type, &layer);
        if (layer != 0) continue;

        // wid
        const wid_num: cg.CFNumberRef = @ptrCast(cg.CFDictionaryGetValue(dict, cg.kCGWindowNumber) orelse continue);
        var wid: i64 = 0;
        _ = cg.CFNumberGetValue(wid_num, cg.kCFNumberSInt64Type, &wid);

        // pid
        const pid_num: cg.CFNumberRef = @ptrCast(cg.CFDictionaryGetValue(dict, cg.kCGWindowOwnerPID) orelse continue);
        var pid: i32 = 0;
        _ = cg.CFNumberGetValue(pid_num, cg.kCFNumberSInt32Type, &pid);

        // bounds
        var x: f64 = 0;
        var y: f64 = 0;
        var width: f64 = 0;
        var height: f64 = 0;
        if (cg.CFDictionaryGetValue(dict, cg.kCGWindowBounds)) |bounds_raw| {
            var rect: cg.CGRect = undefined;
            if (cg.CGRectMakeWithDictionaryRepresentation(@ptrCast(bounds_raw), &rect)) {
                x = rect.origin.x;
                y = rect.origin.y;
                width = rect.size.width;
                height = rect.size.height;
            }
        }

        // owner name
        var owner_buf: [512]u8 = undefined;
        var owner: []const u8 = "";
        if (cg.CFDictionaryGetValue(dict, cg.kCGWindowOwnerName)) |v| {
            if (cg.CFStringGetCString(@ptrCast(v), &owner_buf, owner_buf.len, cg.kCFStringEncodingUTF8) != 0)
                owner = std.mem.sliceTo(&owner_buf, 0);
        }

        // window title
        var title_buf: [512]u8 = undefined;
        var title: []const u8 = "";
        if (cg.CFDictionaryGetValue(dict, cg.kCGWindowName)) |v| {
            if (cg.CFStringGetCString(@ptrCast(v), &title_buf, title_buf.len, cg.kCFStringEncodingUTF8) != 0)
                title = std.mem.sliceTo(&title_buf, 0);
        }

        const line = try std.fmt.bufPrint(&line_buf, "{d:>5}  pid={d:<6}  {d:.0}x{d:.0}  {d:.0},{d:.0}  [{s}] {s}\n", .{
            @as(u64, @intCast(wid)), @as(u32, @intCast(pid)), width, height, x, y, owner, title,
        });
        stdout.writeAll(line) catch |err| switch (err) {
            error.BrokenPipe => return,
            else => return err,
        };
    }
}

// winctl create — creates a new window with the given options
pub const OpenOptions = struct {
    title: [:0]const u8 = "winctl",
    width: f64 = 800,
    height: f64 = 600,
    x: f64 = 0,
    y: f64 = 0,
};

pub fn create(opts: OpenOptions) void {
    const app = objc.getClass("NSApplication").?.msgSend(objc.Object, "sharedApplication", .{});
    app.msgSend(void, "setActivationPolicy:", .{@as(i64, 0)});

    const frame = .{ .x = opts.x, .y = opts.y, .width = opts.width, .height = opts.height };
    const style: u64 = 1 | 2 | 4 | 8; // titled | closable | miniaturizable | resizable
    const win = objc.getClass("NSWindow").?.msgSend(objc.Object, "alloc", .{})
        .msgSend(objc.Object, "initWithContentRect:styleMask:backing:defer:", .{ frame, style, @as(u64, 2), true });

    const ns_title = objc.getClass("NSString").?.msgSend(objc.Object, "stringWithUTF8String:", .{opts.title});
    win.msgSend(void, "setTitle:", .{ns_title});

    const AppDelegate = objc.allocateClassPair(objc.getClass("NSObject").?, "AppDelegate").?;
    _ = AppDelegate.addMethod("applicationShouldTerminateAfterLastWindowClosed:", struct {
        fn impl(self: objc.c.id, sel: objc.c.SEL, _: objc.c.id) callconv(.c) bool {
            _ = self;
            _ = sel;
            return true;
        }
    }.impl);
    objc.registerClassPair(AppDelegate);
    const delegate = AppDelegate.msgSend(objc.Object, "alloc", .{}).msgSend(objc.Object, "init", .{});
    app.msgSend(void, "setDelegate:", .{delegate});

    win.msgSend(void, "makeKeyAndOrderFront:", .{@as(?objc.Object, null)});
    app.msgSend(void, "run", .{});
}
