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


# Mmap file

Creates a memory map of a file using [mmap](https://man7.org/linux/man-pages/man2/mmap.2.html) and simulates some non-sequential reads from the file. Using a memory map means you just index into a slice rather than having to deal with seek to navigate a file.

```zig
{{#include ../src/01-02.zig }}
```


# Find files that have been modified in the last 24 hours

Gets the current working directory by calling `fs.cwd()`, and then iterates files using `walk()`, which will recursively iterate entries in the directory.

For each entry, we check if it's a file, and use `statFile()` to retrieve the file's metadata.

```zig
{{#include ../src/01-03.zig }}
```


## Calculate SHA-256 digest of a file

There are many crypto algorithm implementations in std, `sha256`, `md5` are supported out of box.

```zig
{{#include ../src/02-01.zig }}
```


## Salt and hash a password with PBKDF2

Uses [`std.crypto.pwhash.pbkdf2`] to hash a salted password. The salt is generated
using [`std.rand.DefaultPrng`], which fills the salt byte array with generated
random numbers.

```zig
{{#include ../src/02-02.zig }}
```

[`std.crypto.pwhash.pbkdf2`]: https://ziglang.org/documentation/0.11.0/std/#A;std:crypto.pwhash.pbkdf2
[`std.rand.defaultprng`]: https://ziglang.org/documentation/0.11.0/std/#A;std:rand.DefaultPrng


### Measure the elapsed time between two code sections

[`Instant`] represents a timestamp with respect to the currently executing program that ticks while the program is suspended and can be used to record elapsed time.

Calling [`std.time.Instant.since`] returns a u64 representing nanoseconds elapsed.

This is such a common task, that there is a [`Timer`] for convenience.

```zig
{{#include ../src/03-01.zig }}
```

[`instant`]: https://ziglang.org/documentation/0.11.0/std/#A;std:time.Instant
[`timer`]: https://ziglang.org/documentation/0.11.0/std/#A;std:time.Timer
[`std.time.instant.since`]: https://ziglang.org/documentation/0.11.0/std/#A;std:time.Instant.since


## Listen on unused port TCP/IP

In this example, the port is displayed on the console, and the program will
listen until a request is made. `Ip4Address` assigns a random port when
setting port to 0.

```zig
{{#include ../src/04-01.zig }}
```

When start starts up, try test like this:

```bash
echo "hello zig" | nc localhost <port>
```

By default, the program listens with IPv4. If you want IPv6, use `::1`
instead of `127.0.0.1`, replace `net.Ip4Address.parse` by
`net.Ip6Address.parse` and the field `.in` in the creation of the
`net.Address` with `.in6`.

(And connect to something like `ip6-localhost`, depending on the way
your machine is set up.)

The next section will show how to connect to this server using Zig code.


## TCP Client

In this example, we demonstrate creation of a TCP client to connect to the server from the previous section.
You can run it using `zig build run-04-02 -- <port>`.

```zig
{{#include ../src/04-02.zig }}
```

By default, the program connects with IPv4. If you want IPv6, use
`::1` instead of `127.0.0.1`, replace `net.Address.parseIp4` by
`net.Address.parseIp6`.


## UDP Echo

Similar to the TCP server example, this program will listen on the specified
IP address and port, but for UDP datagrams this time. If data is received,
it will be echoed back to the sender's address.

Although `std.net` is mostly focused on abstractions for TCP (so far), we can still
make use of socket programming to communicate via UDP.

```zig
{{#include ../src/04-03.zig }}
```

After starting the program, test as follows with `nc`, using the `-u` flag for UDP:

```bash
echo "hello zig" | nc -u localhost <port>
```


## GET

Parses the supplied URL and makes a synchronous HTTP GET request
with [`request`]. Prints obtained [`Response`] status and headers.

> Note: Since HTTP support is in early stage, it's recommended to use [libcurl](https://curl.se/libcurl/c/) for any complex task.

```zig
{{#include ../src/05-01.zig }}
```

[`request`]: https://ziglang.org/documentation/0.11.0/std/src/std/http/Client.zig.html#L992
[`response`]: https://ziglang.org/documentation/0.11.0/std/src/std/http/Client.zig.html#L322


## POST

Parses the supplied URL and makes a synchronous HTTP POST request
with [`request`]. Prints obtained [`Response`] status, and data received from server.

> Note: Since HTTP support is in early stage, it's recommended to use [libcurl](https://curl.se/libcurl/c/) for any complex task.

```zig
{{#include ../src/05-02.zig }}
```

[`request`]: https://ziglang.org/documentation/0.11.0/std/src/std/http/Client.zig.html#L992
[`response`]: https://ziglang.org/documentation/0.11.0/std/src/std/http/Client.zig.html#L322


## Generate random numbers

Generates random numbers with the help of a thread-local, cryptographically secure pseudo random number generator [`std.crypto.random`].

```zig
{{#include ../src/06-01.zig }}
```

[`std.crypto.random`]: https://ziglang.org/documentation/0.11.0/std/#A;std:crypto.random


## Spawn a short-lived thread

The example uses [`std.Thread`] for concurrent and parallel programming.
[`std.Thread.spawn`] spawns a new thread to calculate the result.

This example splits the array in half and performs the work in separate threads.

> Note: In order to ensure `t1` thread is completed when spawn `t2` fails, we `defer t1.join()` immediately after spawn `t1`.

```zig
{{#include ../src/07-01.zig }}
```

[`std.thread`]: https://ziglang.org/documentation/0.11.0/std/#A;std:Thread
[`std.thread.spawn`]: https://ziglang.org/documentation/0.11.0/std/#A;std:Thread.spawn


## Share data between two threads

When we want to mutate data shared between threads, [`Mutex`](**Mut**ually **ex**clusive flag) must be used to synchronize threads, otherwise the result maybe unexpected.

```zig
{{#include ../src/07-02.zig}}
```
If we remove Mutex protection, the result will most like be less than 300.

[`Mutex`]: https://ziglang.org/documentation/0.11.0/std/#A;std:Thread.Mutex


## Check number of logical cpu cores

Shows the number of logical CPU cores in the current machine using [`std.Thread.getCpuCount`].

```zig
{{#include ../src/08-01.zig }}
```

[`std.thread.getcpucount`]: https://ziglang.org/documentation/0.11.0/std/#A;std:Thread.getCpuCount


# External Command

Run an external command via [`std.process.Child`], and collect output into `ArrayList` via [pipe].

```zig
{{#include ../src/08-02.zig }}
```

[`std.process.child`]: https://ziglang.org/documentation/0.11.0/std/#A;std:process.Child
[pipe]: https://man7.org/linux/man-pages/man2/pipe.2.html


## Parse a version string.

Constructs a [`std.SemanticVersion`] from a string literal using [`SemanticVersion.parse`].

```zig
{{#include ../src/09-01.zig }}
```

[`std.semanticversion`]: https://ziglang.org/documentation/0.11.0/std/#A;std:SemanticVersion
[`semanticversion.parse`]: https://ziglang.org/documentation/0.11.0/std/#A;std:SemanticVersion.parse
[semantic versioning specification]: http://semver.org/


## Serialize and deserialize JSON

The [`std.json`] provides a set of functions such as [`stringify`] and [`stringifyAlloc`] for serializing JSON.
Additionally, we can use [`parseFromSlice`] function to parse a `[]u8` of JSON.

The example below shows a `[]u8` of JSON being parsed. Compare each member one by one.
Then, we modify the `verified` field to `false` and serialize it back into a JSON string.

```zig
{{#include ../src/10-01.zig }}
```

[`std.json`]: https://ziglang.org/documentation/0.11.0/std/#A;std:json
[`stringify`]: Shttps://ziglang.org/documentation/0.11.0/std/#A;std:json.stringify
[`stringifyalloc`]: https://ziglang.org/documentation/0.11.0/std/#A;std:json.stringifyAlloc
[`parsefromslice`]: https://ziglang.org/documentation/0.11.0/std/#A;std:json.parseFromSlice


## Encode and decode base64

Encodes a byte slice into `base64` string using [`std.base64.standard`] [`encode`]
and decodes it with [`standard`] [`decode`].

```zig
{{#include ../src/10-02.zig }}
```

[`std.base64.standard`]: https://ziglang.org/documentation/0.11.0/std/#A;std:base64.standard
[`standard`]: https://ziglang.org/documentation/0.11.0/std/src/std/base64.zig.html#L29
[`encode`]: https://ziglang.org/documentation/0.11.0/std/#A;std:base64.Base64Encoder.encode
[`decode`]: https://ziglang.org/documentation/0.11.0/std/#A;std:base64.Base64Decoder.decode


## Creating and adding complex numbers

Creates complex numbers of type [`std.math.Complex`]. Both the real and
imaginary part of the complex number must be of the same type.

Performing mathematical operations on complex numbers is the same as on
built in types: the numbers in question must be of the same type (i.e. floats
or integers).

```zig
{{#include ../src/11-01.zig }}
```

[`std.math.complex`]: https://ziglang.org/documentation/0.11.0/std/#A;std:math.Complex


# Bitfield

The fields of a [packed struct](https://ziglang.org/documentation/master/#packed-struct) are always laid out in memory in the order they are written, with no padding, so they are very nice to represent a bitfield.

Boolean values are represented as 1 bit in a packed struct, Zig also has arbitrary bit-width integers, like u28, u1 and so on.

```zig
{{#include ../src/12-01.zig }}
```

## Reference

- [Packed structs in Zig make bit/flag sets trivial | Hexops' devlog](https://devlog.hexops.com/2022/packed-structs-in-zig/)
- [A Better Way to Implement Bit Fields](https://andrewkelley.me/post/a-better-way-to-implement-bit-fields.html)


# Singly Linked List

[Singly linked list] contains nodes linked together. The list contains:
- `head`, head of the list, used for traversal.
- `tail`, tail of the list, used for fast add.
- `len`, length of the list

Operations that can be performed on singly linked lists include:
- Insertion O(1)
- Deletion O(n), which is the most complex since it needs to maintain head/tail pointer.
- Traversal O(n)

```zig
{{#include ../src/12-02.zig }}
```

[Singly linked list]: https://en.wikipedia.org/wiki/Linked_list


# Doubly Linked List

A [doubly linked list] contains nodes that are linked together in both directions, allowing for more efficient operations in some scenarios. Each node in a doubly linked list contains:
- `data`, the value stored in the node.
- `next`, a pointer to the next node in the list.
- `prev`, a pointer to the previous node in the list.

The list itself maintains:
- `head`, the head of the list, used for traversal from the start.
- `tail`, the tail of the list, used for traversal from the end and fast additions.
- `len`, the length of the list, tracking the number of nodes.

Operations that can be performed on doubly linked lists include:
- Insertion at the end O(1), based on the `tail` pointer.
- Insertion at arbitrary positions O(n), due to traversal requirements.
- Deletion O(n), with improved efficiency compared to singly linked lists it could easily find and remove nodes in this list without a full traversal.


```zig
{{#include ../src/12-03.zig }}
```

[doubly linked list]: https://en.wikipedia.org/wiki/Doubly_linked_list


# Argument Parsing

Parsing arguments is common in command line programs and there are some packages in Zig to make this task easier. To name a few:

- [Hejsil/zig-clap](https://github.com/Hejsil/zig-clap)
- [MasterQ32/zig-args](https://github.com/MasterQ32/zig-args/)
- [simargs](https://zigcli.liujiacai.net/docs/modules/simargs/)

Here we will give an example using `simargs`.

```zig
{{#include ../src/13-01.zig }}
```


# SQLite

Although there are some [wrapper package](https://github.com/vrischmann/zig-sqlite) options for SQLite in Zig, they are unstable. So here we will introduce the [C API interface](https://www.sqlite.org/cintro.html).

Data models are introduced [here](database.md).

```zig
{{#include ../src/14-01.zig }}
```


# Postgres

As with [previous section](./14-01-sqlite.md), here we introduce [libpq](https://www.postgresql.org/docs/16/libpq-example.html) interface directly, other than [wrapper package](https://github.com/tonis2/zig-postgres).

Data models used in this demo are the same with the one used in [SQLite section](./14-01-sqlite.md).

> Note: After executing a query with `PQexec` like functions, if there are returning results, check the result with `PGRES_TUPLES_OK`, otherwise `PGRES_COMMAND_OK` should be used.

- <https://www.postgresql.org/docs/current/libpq-exec.html#LIBPQ-PQRESULTSTATUS>

```zig
{{#include ../src/14-02.zig }}
```


# MySQL

As with [sqlite section](./14-01-sqlite.md), here we introduce [libmysqlclient](https://dev.mysql.com/doc/c-api/8.0/en/c-api-basic-interface-usage.html) interface directly.

Data models are introduced [here](database.md).

> Note: After executing a query with `mysql_real_query` like functions, if there are returning results, we must consume the result, otherwise we will get following error when we execute next query.

```
Commands out of sync; you can't run this command now
```

- <https://dev.mysql.com/doc/c-api/8.0/en/mysql-next-result.html>

```zig
{{#include ../src/14-03.zig }}
```


# Regular Expressions

Currently there is no regex support in Zig, so the best way to go is binding with Posix's [regex.h](https://pubs.opengroup.org/onlinepubs/7908799/xsh/regex.h.html).

Interop with C is easy in Zig, but since translate-c doesn't support bitfields, we can't use `regex_t` directly. So here we create a [static C library](https://github.com/zigcc/zig-cookbook/blob/460dea1f2f9937ab512a70683aacab79e34c723a/build.zig#L50) first, providing two functions:

```c
regex_t* alloc_regex_t(void);
void free_regex_t(regex_t* ptr);
```

`regex_t*` is a pointer, it has fixed size, so we can use it directly in Zig.

```zig
{{#include ../src/15-01.zig }}
```

## References

- [regex(3) — Linux manual page](https://man7.org/linux/man-pages/man3/regex.3.html)
- [How to allocate a struct of incomplete type in Zig?](https://stackoverflow.com/a/73095054)
- [Regular Expressions in Zig](https://www.openmymind.net/Regular-Expressions-in-Zig/)


# String Parsing

## String to number/enum

```zig
{{#include ../src/15-02.zig }}
```


# List of strings

```zig
{{#include ../src/16-01.zig}}
```

Output

    Hello
    World
    Zig

# Summary

[Introduction](./intro.md)

- [File System]()

  - [Read file line by line](./01-01-read-file-line-by-line.md)
  - [Mmap file](./01-02-mmap-file.md)
  - [Find Files modified in the last 24 hours](./01-03-file-modified-24h-ago.md)

- [Cryptography]()

  - [Calculate SHA-256 digest of a file](./02-01-sha-digest.md)
  - [Salt and hash a password with PBKDF2](./02-02-pbkdf2.md)

- [Date and Time]()

  - [Measure the elapsed time between two code sections](./03-01-elapsed-time.md)

- [Network]()

  - [Listen on unused port TCP/IP](./04-01-tcp-server.md)
  - [TCP Client](./04-02-tcp-client.md)
  - [UDP Echo](./04-03-udp-echo.md)

- [Web Programming]()

  - [HTTP Get](./05-01-http-get.md)
  - [HTTP Post](./05-02-http-post.md)

- [Algorithms]()

  - [Generate Random Values](./06-01-rand.md)

- [Concurrency]()

  - [Explicit Threads](./07-01-spawn.md)
  - [Shared Data](./07-02-shared-data.md)

- [Operating System]()

  - [Processor](./08-01-cpu-count.md)
  - [External Command](./08-02-external.md)

- [Development Tools]()

  - [Versioning](./09-01-semver.md)

- [Encoding]()

  - [Deserialize JSON](./10-01-json.md)
  - [Encode and decode base64](./10-02-base64.md)

- [Mathematics]()

  - [Complex Numbers](./11-01-complex-numbers.md)

- [Data Structures]()

  - [Bitfield](./12-01-bitfield.md)
  - [Singly Linked List](./12-02-singly-linked-list.md)
  - [Doubly Linked List](./12-03-doubly-linked-list.md)

- [Command line]()

  - [Argument Parsing](./13-01-argparse.md)
  - [ANSI Terminal]()

- [Database](database.md)

  - [SQLite](./14-01-sqlite.md)
  - [Postgres](./14-02-postgres.md)
  - [MySQL](./14-03-mysql.md)

- [Text Processing]()
  - [Regex Expressions](15-01-regex.md)
  - [String Parsing](15-02-string.md)

- [Strings]()
  - [Read a list of strings from a file](16-01-list-of-strings.md)



# Database

This section will demonstrate how to connect to popular databases from Zig.

Data model used is as follows:

1. Create two tables: `cat_colors`, `cats`, `cats` has a reference in `cat_colors`.
2. Create a prepare statement for each table, and insert data.
3. Execute a join query to get `cat_name` and `color_name` at the same time.

## cat_colors

| id  | name  |
| --- | ----- |
| 1   | Blue  |
| 2   | Black |

## cats

| id  | name    | color_id |
| --- | ------- | -------- |
| 1   | Tigger  | 1        |
| 2   | Sammy   | 1        |
| 3   | Oreo    | 2        |
| 4   | Biscuit | 2        |


# Zig Cookbook

[![](https://img.shields.io/discord/1155469703846834187?label=Chat%20on%20Discord)](https://discord.gg/bAehMGPb2R)
[![](https://img.shields.io/github/stars/zigcc/zig-cookbook?style=square&color=#30a14e)](https://github.com/zigcc/zig-cookbook/stargazers)
[![](https://github.com/zigcc/zig-cookbook/actions/workflows/ci.yml/badge.svg)](https://github.com/zigcc/zig-cookbook/actions/workflows/ci.yml)
[![](https://github.com/zigcc/zig-cookbook/actions/workflows/pages.yml/badge.svg)](https://github.com/zigcc/zig-cookbook/actions/workflows/pages.yml)

[Zig cookbook](https://github.com/zigcc/zig-cookbook) is a collection of simple Zig programs that demonstrate good practices to accomplish common programming tasks.

> - Main branch tracks Zig 0.13.0 and master, and ensured on Linux and macOS via GitHub actions.
> - Zig 0.11.0 support can be found in [here](https://github.com/zigcc/zig-cookbook/tree/0.11.0).

# How to use

[The website](https://cookbook.ziglang.cc/) is generated by [mdbook](https://rust-lang.github.io/mdBook/), `mdbook serve` will start a server at `http://localhost:3000` for preview.

Each recipe is accompanied by an illustrative example named after its corresponding sequence number. These examples can be executed using the command `zig build run-{chapter-num}-{sequence-num}`, or `zig build run-all` to execute all.

> ## Note
> Some recipes may depend on system libraries
> - Use `make install-deps` to install client libraries, and
> - `docker-compose up -d` to start required databases.

# Contributing

This cookbook is a work in progress, and we welcome contributions from the community. If you have a favorite recipe that you'd like to share, please submit a [pull request](https://github.com/zigcc/zig-cookbook/pulls).

# Acknowledgment

When working on zig-cookbook, we benefit a lot from several similar projects, thanks for their awesome work.

- [Rust Cookbook](https://github.com/rust-lang-nursery/rust-cookbook)

# Star History

[![Star History Chart](https://api.star-history.com/svg?repos=zigcc/zig-cookbook&type=Date)](https://star-history.com/#zigcc/zig-cookbook&Date)

# License

The markdown files are licensed under [CC BY-NC-ND 4.0 DEED](https://creativecommons.org/licenses/by-nc-nd/4.0/), and zig files are under MIT.


