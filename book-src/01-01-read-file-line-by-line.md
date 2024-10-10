# Read file line by line

There is a [`Reader`] type in Zig, which provides various methods to read file, such as `readAll`, `readInt`. Here we will use `streamUntilDelimiter` to split lines.


```zig
{{#include ../src/01-01.zig }}
```

Output

    1-- * Communicate intent precisely.
    2-- * Edge cases matter.
    3-- * Favor reading code over writing code.
    4-- * Only one obvious way to do things.
    5-- * Runtime crashes are better than bugs.
    6-- * Compile errors are better than runtime crashes.
    7-- * Incremental improvements.
    8-- * Avoid local maximums.
    9-- * Reduce the amount one must remember.
    10-- * Focus on code rather than style.
    11-- * Resource allocation may fail; resource deallocation must succeed.
    12-- * Memory is a resource.
    13-- * Together we serve the users.
    Total lines: 13



[`reader`]: https://ziglang.org/documentation/0.11.0/std/#A;std:io.Reader
