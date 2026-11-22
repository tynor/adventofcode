const std = @import("std");

const Io = std.Io;
const Dir = Io.Dir;
const File = Io.File;
const AutoHashMap = std.AutoHashMapUnmanaged;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    const gpa = init.gpa;

    const page_size = std.heap.pageSize();

    const input_path = init.minimal.args.vector[1];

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

    // part 1
    {
        var visited: AutoHashMap(struct { i32, i32 }, void) = .empty;
        defer visited.deinit(gpa);
        var x: i32 = 0;
        var y: i32 = 0;
        try visited.put(gpa, .{ x, y }, {});
        for (input) |c| {
            switch (c) {
                '^' => y += 1,
                'v' => y -= 1,
                '>' => x += 1,
                '<' => x -= 1,
                else => {},
            }
            try visited.put(gpa, .{ x, y }, {});
        }

        try w.interface.print("part 1: {}\n", .{ visited.size });
    }

    // part 2
    {
        var visited: AutoHashMap(struct { i32, i32 }, void) = .empty;
        defer visited.deinit(gpa);
        var coords = [_]struct { i32, i32 }{
            .{ 0, 0 },
            .{ 0, 0 },
        };
        try visited.put(gpa, .{ 0, 0 }, {});
        var i: u1 = 0;
        for (input) |c| {
            const p = &coords[i];
            switch (c) {
                '^' => p[1] += 1,
                'v' => p[1] -= 1,
                '>' => p[0] += 1,
                '<' => p[0] -= 1,
                else => {},
            }
            try visited.put(gpa, p.*, {});
            i +%= 1;
        }

        try w.interface.print("part 2: {}\n", .{ visited.size });
    }
}
