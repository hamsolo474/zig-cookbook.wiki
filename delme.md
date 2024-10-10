
delme
===============


```zig
const std = @import("std");
const fs = std.fs;
const print = std.debug.print;

pub fn main() !void {
    // const allocator = std.heap.page_allocator;
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();
    // const file = try fs.cwd().openFile("tests/zig-zen.txt", .{});
    const file = try std.fs.cwd().openFile("filenames.txt", .{});
    defer file.close();

    const fileContents = try file.readToEndAlloc(allocator, std.math.maxInt(usize));
    defer allocator.free(fileContents);

    var lines = std.mem.splitAny(u8, fileContents, "\n");
    print("{s?}", .{lines.next()});
    // print("Index 1 is {s}", .{lines[1]});
    while (lines.next()) |line| {
        print("{s}\n", .{line});
    }
}
       
```
