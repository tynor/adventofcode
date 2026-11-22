const std = @import("std");

const Io = std.Io;
const Dir = Io.Dir;
const File = Io.File;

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
        var total: i32 = 0;

        var iter = std.mem.splitScalar(u8, input, '\n');
        while (iter.next()) |line| {
            if (line.len == 0) {
                continue;
            }

            var line_iter = std.mem.splitScalar(u8, line, 'x');

            const length = try std.fmt.parseInt(i32, line_iter.next().?, 10);
            const width = try std.fmt.parseInt(i32, line_iter.next().?, 10);
            const height = try std.fmt.parseInt(i32, line_iter.next().?, 10);

            const side0 = length * width;
            const side1 = width * height;
            const side2 = height * length;

            total += (2 * (side0 + side1 + side2)) + @min(side0, side1, side2);
        }

        try w.interface.print("part 1: {}\n", .{ total });
    }

    // part 2
    {
        var total: i32 = 0;

        var iter = std.mem.splitScalar(u8, input, '\n');
        while (iter.next()) |line| {
            if (line.len == 0) {
                continue;
            }

            var line_iter = std.mem.splitScalar(u8, line, 'x');

            const length = try std.fmt.parseInt(i32, line_iter.next().?, 10);
            const width = try std.fmt.parseInt(i32, line_iter.next().?, 10);
            const height = try std.fmt.parseInt(i32, line_iter.next().?, 10);

            total += 2 * (length + width + height - @max(length, width, height));
            total += length * width * height;
        }

        try w.interface.print("part 2: {}\n", .{ total });
    }
}
