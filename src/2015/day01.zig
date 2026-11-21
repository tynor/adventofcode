const std = @import("std");

const Io = std.Io;

pub fn main(init: std.process.Init) !void {
    const io = init.io;

    const input_path = init.minimal.args.vector[1];

    const stdout = Io.File.stdout();
    var stdout_buf: [1024]u8 = undefined;
    var w = stdout.writerStreaming(io, &stdout_buf);
    defer w.flush() catch {};

    const input_file = try Io.Dir.cwd().openFile(
        io,
        std.mem.span(input_path),
        .{
            .allow_directory = false,
        },
    );
    var input_buf: [1024]u8 = undefined;
    var r = input_file.reader(io, &input_buf);

    const input = try r.interface.allocRemaining(init.gpa, .unlimited);
    defer init.gpa.free(input);

    // part 1
    {
        var floor: i32 = 0;
        for (input) |c| {
            switch (c) {
                '(' => floor += 1,
                ')' => floor -= 1,
                else => {},
            }
        }

        try w.interface.print("part 1: {}\n", .{ floor });
    }

    // part 2
    {
        var floor: i32 = 0;
        for (input, 1..) |c, i| {
            switch (c) {
                '(' => floor += 1,
                ')' => floor -= 1,
                else => {},
            }
            if (floor < 0) {
                try w.interface.print("part 2: {}\n", .{ i });
                break;
            }
        }
    }
}
