const std = @import("std");

pub fn build(b: *std.Build) void {
    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const objc_dep = b.dependency("zig_objc", .{
        .target = target,
        .optimize = optimize,
    }).module("objc");

    // Library module — importable by other Zig projects
    const window_mod = b.addModule("window", .{
        .root_source_file = b.path("src/window.zig"),
        .target = target,
    });
    window_mod.addImport("objc", objc_dep);
    window_mod.linkFramework("Cocoa", .{});
    window_mod.linkFramework("CoreGraphics", .{});

    // CLI executable
    const exe = b.addExecutable(.{
        .name = "winctl",
        .root_module = b.createModule(.{
            .root_source_file = b.path("src/main.zig"),
            .target = target,
            .optimize = optimize,
        }),
    });
    exe.root_module.addImport("window", window_mod);
    exe.root_module.addImport("clap", b.dependency("clap", .{
        .target = target,
        .optimize = optimize,
    }).module("clap"));

    b.installArtifact(exe);

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.step.dependOn(b.getInstallStep());
    const run_step = b.step("run", "Run the app");
    run_step.dependOn(&run_cmd.step);
}
