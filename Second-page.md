Some contents

```zig
const std = @import("std");

pub fn main() !void { // ErrorUnion because we use try
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    const allocator = gpa.allocator();

    var list = std.ArrayList([]const u8).init(allocator);
    defer list.deinit();

    try list.append("Hello");
    try list.append("World");
    try list.append("Zig");

    for (list.items) |item| {
        std.debug.print("{s}\n", .{item});
    }
    std.debug.print("Index 1: {s}\n",.{list.items[1]});
}

```