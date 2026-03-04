const objc = @import("objc");

pub const OpenOptions = struct { title: [:0]const u8 = "window-zig", width: f64 = 800, height: f64 = 600, x: f64 = 0, y: f64 = 0 };

pub fn open(opts: OpenOptions) void {
    const app = objc.getClass("NSApplication").?.msgSend(objc.Object, "sharedApplication", .{});
    app.msgSend(void, "setActivationPolicy:", .{@as(i64, 0)});

    const frame = .{ .x = opts.x, .y = opts.y, .width = opts.width, .height = opts.height };
    const style: u64 = 1 | 2 | 4 | 8; // titled | closable | miniaturizable | resizable
    const win = objc.getClass("NSWindow").?.msgSend(objc.Object, "alloc", .{})
        .msgSend(objc.Object, "initWithContentRect:styleMask:backing:defer:", .{ frame, style, @as(u64, 2), true });

    const ns_title = objc.getClass("NSString").?.msgSend(objc.Object, "stringWithUTF8String:", .{opts.title});
    win.msgSend(void, "setTitle:", .{ns_title});

    // App delegate: terminate when last window closes (standard macOS pattern)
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
