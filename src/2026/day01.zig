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

    var freq: std.AutoHashMapUnmanaged(i32, i32) = .empty;
    defer freq.deinit(gpa);

    var it = std.mem.splitScalar(u8, input, '\n');
    while (it.next()) |s| {
        if (s.len == 0) {
            continue;
        }
        const id = try std.fmt.parseInt(i32, s, 10);
        const res = try freq.getOrPut(gpa, id);
        if (res.found_existing) {
            res.value_ptr.* += 1;
        } else {
            res.value_ptr.* = 1;
        }
    }

    const Item = struct {
        freq: i32,
        id: i32,

        fn lessThan(_: void, lhs: @This(), rhs: @This()) bool {
            return lhs.freq > rhs.freq;
        }
    };
    var items: std.ArrayList(Item) = try .initCapacity(gpa, freq.count());
    defer items.deinit(gpa);
    var freq_it = freq.iterator();
    while (freq_it.next()) |ent| {
        items.appendAssumeCapacity(.{
            .freq = ent.value_ptr.*,
            .id = ent.key_ptr.*,
        });
    }

    std.sort.pdq(Item, items.items, {}, Item.lessThan);

    // part 1
    {
        const id0 = items.items[0].id;
        const id1 = items.items[1].id;
        const id2 = items.items[2].id;

        try w.interface.print("part 1: {}\n", .{ id0 * id1 * id2 });
    }

    // part 2
    {
        const end = items.items.len;
        const id0 = items.items[end - 1].id;
        const id1 = items.items[end - 2].id;
        const id2 = items.items[end - 3].id;

        try w.interface.print("part 2: {}\n", .{ id0 * id1 * id2 });
    }
}
