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

    const prefix = std.mem.trim(u8, input, " \t\r\n");
    var buf: [128]u8 = undefined;

    // part 1
    {
        var i: u32 = 0;
        while (true) {
            i += 1;

            const end = std.fmt.printInt(&buf, i, 10, .lower, .{});

            var h: std.crypto.hash.Md5 = .init(.{});
            h.update(prefix);
            h.update(buf[0..end]);

            const raw = h.finalResult();
            const result = std.fmt.bytesToHex(raw, .lower);
            if (std.mem.startsWith(u8, &result, "00000")) {
                try w.interface.print("part 1: {}\n", .{ i });
                break;
            }
        }
    }

    // part 2
    {
        var i: u32 = 0;
        while (true) {
            i += 1;

            const end = std.fmt.printInt(&buf, i, 10, .lower, .{});

            var h: std.crypto.hash.Md5 = .init(.{});
            h.update(prefix);
            h.update(buf[0..end]);

            const raw = h.finalResult();
            const result = std.fmt.bytesToHex(raw, .lower);
            if (std.mem.startsWith(u8, &result, "000000")) {
                try w.interface.print("part 2: {}\n", .{ i });
                break;
            }
        }
    }
}
