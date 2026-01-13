// Example 4: Zig's explicit memory management with allocators
// No hidden allocations - you control all memory!

const std = @import("std");

/// Demonstrates different allocator types
pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    try stdout.print("=== Zig Allocators Example ===\n\n", .{});

    // Example 1: General Purpose Allocator (GPA)
    // Good for general use, includes leak detection
    try stdout.print("1. GeneralPurposeAllocator (with leak detection):\n", .{});
    {
        var gpa = std.heap.GeneralPurposeAllocator(.{}){};
        defer {
            const leaked = gpa.deinit();
            if (leaked == .leak) {
                std.debug.print("  MEMORY LEAK DETECTED!\n", .{});
            }
        }
        const allocator = gpa.allocator();

        // Allocate a slice
        const numbers = try allocator.alloc(i32, 5);
        defer allocator.free(numbers);

        for (numbers, 0..) |*num, i| {
            num.* = @intCast(i * 10);
        }

        try stdout.print("  Allocated array: [", .{});
        for (numbers, 0..) |num, i| {
            try stdout.print("{d}", .{num});
            if (i < numbers.len - 1) try stdout.print(", ", .{});
        }
        try stdout.print("]\n", .{});
    }

    // Example 2: Arena Allocator
    // Fast allocation, free everything at once
    try stdout.print("\n2. ArenaAllocator (bulk deallocation):\n", .{});
    {
        var arena = std.heap.ArenaAllocator.init(std.heap.page_allocator);
        defer arena.deinit(); // Frees ALL allocations at once!
        const allocator = arena.allocator();

        try stdout.print("  Allocating multiple arrays:\n", .{});

        // Multiple allocations
        const arr1 = try allocator.alloc(u8, 100);
        const arr2 = try allocator.alloc(u8, 200);
        const arr3 = try allocator.alloc(u8, 300);

        try stdout.print("    Array 1: {d} bytes\n", .{arr1.len});
        try stdout.print("    Array 2: {d} bytes\n", .{arr2.len});
        try stdout.print("    Array 3: {d} bytes\n", .{arr3.len});
        try stdout.print("  All freed with single arena.deinit()!\n", .{});

        // No need for individual frees!
    }

    // Example 3: FixedBufferAllocator
    // Stack-based, no heap allocation
    try stdout.print("\n3. FixedBufferAllocator (stack-based):\n", .{});
    {
        var buffer: [1024]u8 = undefined;
        var fba = std.heap.FixedBufferAllocator.init(&buffer);
        const allocator = fba.allocator();

        const text = try allocator.dupe(u8, "Hello from stack!");
        try stdout.print("  Allocated on stack: '{s}'\n", .{text});
        try stdout.print("  Buffer usage: {d}/{d} bytes\n", .{ fba.end_index, buffer.len });

        // Automatically freed when buffer goes out of scope
    }

    // Example 4: Creating dynamic data structures
    try stdout.print("\n4. Dynamic ArrayList with allocator:\n", .{});
    {
        var gpa = std.heap.GeneralPurposeAllocator(.{}){};
        defer _ = gpa.deinit();
        const allocator = gpa.allocator();

        var list = std.ArrayList(i32).init(allocator);
        defer list.deinit();

        try list.append(10);
        try list.append(20);
        try list.append(30);
        try list.append(40);
        try list.append(50);

        try stdout.print("  ArrayList contents: [", .{});
        for (list.items, 0..) |item, i| {
            try stdout.print("{d}", .{item});
            if (i < list.items.len - 1) try stdout.print(", ", .{});
        }
        try stdout.print("]\n", .{});
        try stdout.print("  Capacity: {d}, Length: {d}\n", .{ list.capacity, list.items.len });
    }

    // Example 5: HashMap with allocator
    try stdout.print("\n5. HashMap with allocator:\n", .{});
    {
        var gpa = std.heap.GeneralPurposeAllocator(.{}){};
        defer _ = gpa.deinit();
        const allocator = gpa.allocator();

        var map = std.StringHashMap(i32).init(allocator);
        defer map.deinit();

        try map.put("apple", 5);
        try map.put("banana", 3);
        try map.put("orange", 7);

        try stdout.print("  HashMap contents:\n", .{});
        var it = map.iterator();
        while (it.next()) |entry| {
            try stdout.print("    '{s}' -> {d}\n", .{ entry.key_ptr.*, entry.value_ptr.* });
        }
    }

    try stdout.print("\n=== Key Points ===\n", .{});
    try stdout.print("- No hidden allocations - all memory is explicit\n", .{});
    try stdout.print("- Choose the right allocator for your use case\n", .{});
    try stdout.print("- Built-in leak detection in debug mode\n", .{});
    try stdout.print("- defer ensures cleanup happens automatically\n", .{});
}
