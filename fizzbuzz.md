
fizzbuzz
===============


```zig
const std = @import("std");
const print = std.debug.print;
pub fn main() void{
    for (1..101) |i| {
        var val = "    ";
        print("{d} ", .{i});
        if (i%3 == 0){
            val = "Fizz";
            print("{s}", .{val});
        }
        if (i%5 == 0) {
            val = "Buzz";
            print("{s}", .{val});
        }
        print("\n", .{});
    }

}

```
