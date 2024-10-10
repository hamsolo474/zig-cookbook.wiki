
zig_notes.md
===============


```zig

POINTERS
========

Asterisk before a type indicates this will be a pointer, whos value is type

What is a pointer? It's a reference to a value. In this example
bar is a reference to the memory space that currently contains the
value 5.

A cheatsheet given the above declarations:

    FREE ZIG POINTER CHEATSHEET! (Using u8 as the example type.)
    +---------------+----------------------------------------------+
    |  u8           |  one u8                                      |
    |  *u8          |  pointer to one u8                           |
    |  [2]u8        |  two u8s                                     |
    |  [*]u8        |  pointer to unknown number of u8s            |
    |  [*]const u8  |  pointer to unknown number of immutable u8s  |
    |  *[2]u8       |  pointer to an array of 2 u8s                |
    |  *const [2]u8 |  pointer to an immutable array of 2 u8s      |
    |  []u8         |  slice of u8s                                |
    |  []const u8   |  slice of immutable u8s                      |
    +---------------+----------------------------------------------+

    u8         the type of a u8 value
    foo        the value 5
    *u8        the type of a pointer to a u8 value
    &foo       a reference to foo
    bar        a pointer to the value at foo
    bar.*      the value 5 (the dereferenced value "at" bar)

    const print = std.debug.print;
    const foo: u8 = 5;
    const bar: *const u8 = &foo;
    print("\n\n\n",.{});
    print("Foo Value {}\n",.{foo, }); //5
    print("Foo Reference {}\n",.{&foo}); //u8@1003d58
    print("Foo Pointer {}\n",.{bar, }); //u8@1003d58
    print("Foo Dereferenced Value {}\n",.{ bar.*, }); //5

You can always make a const pointer to a mutable value (var), but
you cannot make a var pointer to an immutable value (const).
The tricky part is that the pointer's mutability (var vs const) refers
to the ability to change what the pointer POINTS TO, not the ability
to change the VALUE at that location!

    const locked: u8 = 5;
    var unlocked: u8 = 10;

    const p1: *const u8 = &locked;
    var   p2: *const u8 = &locked;

Both p1 and p2 point to constant values which cannot change. However,
p2 can be changed to point to something else and p1 cannot!

    const p3: *u8 = &unlocked;
    var   p4: *u8 = &unlocked;
    const p5: *const u8 = &unlocked;
    var   p6: *const u8 = &unlocked;

Here p3 and p4 can both be used to change the value they point to but
p3 cannot point at anything else.
What's interesting is that p5 and p6 act like p1 and p2, but point to
the value at "unlocked". This is what we mean when we say that we can
make a constant reference to any value!


Now let's use pointers to do something we haven't been
able to do before: pass a value by reference to a function.

Why would we wish to pass a pointer to an integer variable
rather than the integer value itself? Because then we are
allowed to *change* the value of the variable!

    +-----------------------------------------------+
    | Pass by reference when you want to change the |
    | pointed-to value. Otherwise, pass the value.  |
    +-----------------------------------------------+


This function should take a reference to a u8 value and set it to 5.

    makeFive(&num);
    fn makeFive(x: *u8) void {
        x.* = 5; // fix me!
    }


**WRONG**

Ampersand before a value indicates that this is the value found at the pointer


String slicing
==========

Zig strings literals are immutable const values and arrays of u8's, so you need {s} when printing them.

    const example = "DELETE Hello World! DELETE";
    const hello: []const u8 = example[9...14];
    fn printExample(inputString: []const u8){ ... }

Questions
=========

How do I given an array of u8, add one to each element in the list?

    const originalVals = [_]u8{-1,0,1,2};
    const targetValues = [_]u8{0,1,2,3};
something like this

    nums = [i+1 for i in [-1,0,1,2]]


Painful lessons
==============

Anything that has the capability of returning an error even if it won't, NEEDS to have an ErrorUnion return type.
Dont make this mistake again.

    pub fn main() void {
        var a = "a";
        try a = "b"; // Try can return an error
    }

```
