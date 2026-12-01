const std = @import("std");

fn downloadFile(
    b: *std.Build,
    url: []const u8,
    filename: []const u8,
    session: []const u8,
) std.Build.LazyPath {
    const download = b.addSystemCommand(&.{
        "curl",
        "--fail",
        "--location",
        "--silent",
        "--show-error",
        "--output",
    });

    const file = download.addOutputFileArg(filename);

    download.addArgs(&.{
        "--cookie",
        b.fmt("session={s}", .{ session }),
        url,
    });

    return file;
}

const Year = enum {
    @"2015",
    @"2026",
};

const Day = enum {
    @"1",
    @"2",
    @"3",
    @"4",
};

fn lastValue(comptime E: type) E {
    const all_values = std.enums.values(E);
    const values_len = all_values.len;
    return all_values[values_len-1];
}

pub fn build(b: *std.Build) void {
    const year = b.option(Year, "year", "Select the year")
        orelse lastValue(Year);

    const day = b.option(Day, "day", "Select the day") orelse lastValue(Day);

    const session = b.option([]const u8, "session", "AOC session cookie")
        orelse @panic("session cookie is required");

    const target = b.standardTargetOptions(.{});
    const optimize = b.standardOptimizeOption(.{});

    const mod = b.addModule("aoc", .{
        .root_source_file = b.path("src/root.zig"),
        .target = target,
    });

    const year_str = @tagName(year);
    const day_str = @tagName(day);

    const exe_root_file = b.fmt("src/{s}/day{s:0>2}.zig", .{
        year_str,
        day_str,
    });

    const exe = b.addExecutable(.{
        .name = b.fmt("aoc_y{s}_d{s:0>2}", .{ year_str, day_str }),
        .root_module = b.createModule(.{
            .root_source_file = b.path(exe_root_file),
            .target = target,
            .optimize = optimize,
            .imports = &.{
                .{ .name = "aoc", .module = mod },
            },
        }),
    });
    b.installArtifact(exe);

    const url = b.fmt("https://adventofcode.com/{s}/day/{s}/input", .{
        year_str,
        day_str,
    });

    const input = downloadFile(b, url, "input.txt", session);
    const install_input = b.addInstallFileWithDir(
        input,
        .{ .custom = "inputs" },
        b.fmt("input_y{s}_d{s:0>2}.txt", .{ year_str, day_str }),
    );
    b.getInstallStep().dependOn(&install_input.step);

    const run_step = b.step("run", "Run the app");

    const run_cmd = b.addRunArtifact(exe);
    run_cmd.addFileArg(input);
    run_step.dependOn(&run_cmd.step);
}
