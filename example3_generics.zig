// Example 3: Generic data structures and compile-time polymorphism
// Zig uses comptime parameters for zero-cost generics

const std = @import("std");

/// Generic Stack implementation that works with any type
fn Stack(comptime T: type) type {
    return struct {
        items: []T,
        len: usize,
        allocator: std.mem.Allocator,

        const Self = @This();

        pub fn init(allocator: std.mem.Allocator) !Self {
            return Self{
                .items = try allocator.alloc(T, 8),
                .len = 0,
                .allocator = allocator,
            };
        }

        pub fn deinit(self: *Self) void {
            self.allocator.free(self.items);
        }

        pub fn push(self: *Self, item: T) !void {
            if (self.len >= self.items.len) {
                const new_cap = self.items.len * 2;
                self.items = try self.allocator.realloc(self.items, new_cap);
            }
            self.items[self.len] = item;
            self.len += 1;
        }

        pub fn pop(self: *Self) ?T {
            if (self.len == 0) return null;
            self.len -= 1;
            return self.items[self.len];
        }

        pub fn peek(self: *Self) ?T {
            if (self.len == 0) return null;
            return self.items[self.len - 1];
        }

        pub fn isEmpty(self: *Self) bool {
            return self.len == 0;
        }
    };
}

/// Generic function to find maximum value
fn max(comptime T: type, a: T, b: T) T {
    return if (a > b) a else b;
}

/// Generic function to swap two values
fn swap(comptime T: type, a: *T, b: *T) void {
    const temp = a.*;
    a.* = b.*;
    b.* = temp;
}

/// Generic pair type
fn Pair(comptime T: type, comptime U: type) type {
    return struct {
        first: T,
        second: U,

        pub fn init(first: T, second: U) @This() {
            return .{ .first = first, .second = second };
        }
    };
}

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();
    var gpa = std.heap.GeneralPurposeAllocator(.{}){};
    defer _ = gpa.deinit();
    const allocator = gpa.allocator();

    try stdout.print("=== Zig Generics Example ===\n\n", .{});

    // Example 1: Generic stack with integers
    try stdout.print("1. Generic Stack with integers:\n", .{});
    var int_stack = try Stack(i32).init(allocator);
    defer int_stack.deinit();

    try int_stack.push(10);
    try int_stack.push(20);
    try int_stack.push(30);

    try stdout.print("  Pushed: 10, 20, 30\n", .{});
    try stdout.print("  Peek: {d}\n", .{int_stack.peek().?});
    try stdout.print("  Popping: ", .{});

    while (int_stack.pop()) |val| {
        try stdout.print("{d} ", .{val});
    }
    try stdout.print("\n", .{});

    // Example 2: Generic stack with strings
    try stdout.print("\n2. Generic Stack with strings:\n", .{});
    var string_stack = try Stack([]const u8).init(allocator);
    defer string_stack.deinit();

    try string_stack.push("Hello");
    try string_stack.push("Zig");
    try string_stack.push("World");

    try stdout.print("  Pushed: 'Hello', 'Zig', 'World'\n", .{});
    try stdout.print("  Popping: ", .{});

    while (string_stack.pop()) |val| {
        try stdout.print("'{s}' ", .{val});
    }
    try stdout.print("\n", .{});

    // Example 3: Generic functions
    try stdout.print("\n3. Generic Functions:\n", .{});
    try stdout.print("  max(i32, 10, 20) = {d}\n", .{max(i32, 10, 20)});
    try stdout.print("  max(f64, 3.14, 2.71) = {d:.2}\n", .{max(f64, 3.14, 2.71)});

    var x: i32 = 5;
    var y: i32 = 10;
    try stdout.print("  Before swap: x={d}, y={d}\n", .{ x, y });
    swap(i32, &x, &y);
    try stdout.print("  After swap: x={d}, y={d}\n", .{ x, y });

    // Example 4: Generic pair types
    try stdout.print("\n4. Generic Pair Type:\n", .{});
    const int_string_pair = Pair(i32, []const u8).init(42, "answer");
    try stdout.print("  Pair(i32, string): ({d}, '{s}')\n", .{ int_string_pair.first, int_string_pair.second });

    const float_bool_pair = Pair(f64, bool).init(3.14, true);
    try stdout.print("  Pair(f64, bool): ({d:.2}, {any})\n", .{ float_bool_pair.first, float_bool_pair.second });

    try stdout.print("\nAll generics resolved at compile time - zero runtime cost!\n", .{});
}
