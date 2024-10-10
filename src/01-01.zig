const std = @import("std");
const fs = std.fs;
const print = std.debug.print;

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    var gpa1 = std.heap.GeneralPurposeAllocator(.{}){};
    // defer just gets run at the end of main, theres nothing special about this
    // you dont need to do the _ assignment
    defer _ = gpa.deinit(); // How does this work, what is _?
    defer _ = gpa1.deinit(); // How does this work, what is _?
    const allocator = gpa.allocator();
    const allocator1 = gpa.allocator();

    const file = try fs.cwd().openFile("tests/zig-zen.txt", .{});
    defer file.close();

    // Wrap the file reader in a buffered reader.
    // Since it's usually faster to read a bunch of bytes at once.
    var buf_reader = std.io.bufferedReader(file.reader()); // This MUST be a VAR otherwise there are errors
    const reader = buf_reader.reader();
    // const reader = std.io.bufferedReader(file.reader()).reader(); // This fails on a parameter type error

    var line = std.ArrayList(u8).init(allocator);
    var list = std.ArrayList([] const u8).init(allocator1);
    defer line.deinit();
    defer list.deinit();

    const writer = line.writer();
    var line_no: usize = 0;
    while (reader.streamUntilDelimiter(writer, '\n', null)) {
        // Clear the line so we can reuse it.
        defer line.clearRetainingCapacity();
        line_no += 1;

        try list.append(allocator.dupe([]u8, line.items));
        print("{d}--{s}\n", .{ line_no, line.items });
    } else |err| switch (err) {
        error.EndOfStream => { // end of file
            if (line.items.len > 0) { // Handle cases where theres info on the last line
                line_no += 1;
                // try list.append(line.items);
                try list.append(allocator.dupe(u8, line.items));
                print("{d}--{s}\n", .{ line_no, line.items });
            }
        },
        else => return err, // Propagate error
    }

    for (list.items) |i| {
        print("{s}\n",.{i});
    }
    print("Total lines: {d}\n", .{line_no});
}
