const std = @import("std");

const Io = std.Io;
const Dir = Io.Dir;
const File = Io.File;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const input_path = init.minimal.args.vector[1];

    const page_size = std.heap.pageSize();

    const stdout_buf = try gpa.alloc(u8, page_size);
    defer gpa.free(stdout_buf);
    var w = File.stdout().writerStreaming(io, stdout_buf);
    defer w.flush() catch {};

    const input_file = try Dir.cwd().openFile(
        io,
        std.mem.span(input_path),
        .{
            .allow_directory = false,
        },
    );
    var r = input_file.reader(io, &.{});

    const input = try r.interface.allocRemaining(gpa, .unlimited);
    defer gpa.free(input);

    const waypoints = "roygbvroygbv";

    // part 1
    {
        var distance: usize = 0;
        var pos: usize = 0;
        for (input) |c| {
            if (c <= ' ') {
                continue;
            }

            const n = std.mem.findScalar(u8, waypoints[pos+1..], c).? + 1;
            distance += n;
            pos += n;
            if (pos >= (waypoints.len / 2)) {
                pos -= waypoints.len / 2;
            }
        }

        try w.interface.print("part 1: {}\n", .{ distance });
    }

    // part 2
    {
        var counts: [1 << 3]usize = @splat(0);
        for (input) |c| {
            counts[waypointIndex(c)] += 1;
        }

        var distance = counts[0] * 6;
        var pos: usize = 0;
        for (1..6) |ri| {
            const i = 6 - ri;
            if (counts[i] == 0) {
                continue;
            }

            const c = waypoints[i];
            const n = std.mem.findScalar(u8, waypoints[pos+1..], c).? + 1;
            distance += n;
            pos += n;
            if (pos >= (waypoints.len / 2)) {
                pos -= waypoints.len / 2;
            }

            distance += (counts[i] - 1) * 6;
        }

        try w.interface.print("part 2: {}\n", .{ distance });
    }
}

fn waypointIndex(c: u8) u3 {
    return switch (c) {
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        'v' => 5,
        else => 6,
    };
}
