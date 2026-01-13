// Example 5: C Interoperability
// Zig can directly call C functions and use C types

const std = @import("std");
const c = @cImport({
    @cInclude("time.h");
    @cInclude("math.h");
    @cInclude("string.h");
});

/// Wrapper for C's time functions
fn getCurrentTime() c.time_t {
    return c.time(null);
}

/// Wrapper for C's localtime
fn getLocalTime(time_val: c.time_t) ?*c.struct_tm {
    const result = c.localtime(&time_val);
    return if (result != null) result else null;
}

/// Demonstrates C string manipulation
fn demonstrateCStrings() !void {
    const stdout = std.io.getStdOut().writer();

    // C strings are null-terminated
    const c_str1: [*c]const u8 = "Hello from C";
    const c_str2: [*c]const u8 = " and Zig!";

    // Use C's strlen
    const len1 = c.strlen(c_str1);
    const len2 = c.strlen(c_str2);

    try stdout.print("  C string 1: '{s}' (length: {d})\n", .{ c_str1, len1 });
    try stdout.print("  C string 2: '{s}' (length: {d})\n", .{ c_str2, len2 });

    // Allocate buffer for concatenation
    var buffer: [100]u8 = undefined;
    @memset(&buffer, 0);

    // Use C's string functions
    _ = c.strcpy(&buffer, c_str1);
    _ = c.strcat(&buffer, c_str2);

    const result_len = c.strlen(&buffer);
    try stdout.print("  Concatenated: '{s}' (length: {d})\n", .{ &buffer, result_len });
}

/// Demonstrates C math functions
fn demonstrateCMath() !void {
    const stdout = std.io.getStdOut().writer();

    const x: f64 = 2.0;
    const y: f64 = 3.0;

    // Call C math functions directly
    const power_result = c.pow(x, y);
    const sqrt_result = c.sqrt(16.0);
    const sin_result = c.sin(std.math.pi / 2.0);
    const log_result = c.log(std.math.e);

    try stdout.print("  pow({d}, {d}) = {d}\n", .{ x, y, power_result });
    try stdout.print("  sqrt(16.0) = {d}\n", .{sqrt_result});
    try stdout.print("  sin(π/2) = {d:.6}\n", .{sin_result});
    try stdout.print("  log(e) = {d:.6}\n", .{log_result});
}

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    try stdout.print("=== Zig C Interoperability Example ===\n\n", .{});

    // Example 1: Using C's time functions
    try stdout.print("1. C Time Functions:\n", .{});
    const current_time = getCurrentTime();
    try stdout.print("  Current Unix timestamp: {d}\n", .{current_time});

    if (getLocalTime(current_time)) |local_time| {
        try stdout.print("  Local time: {d:0>2}:{d:0>2}:{d:0>2}\n", .{
            local_time.tm_hour,
            local_time.tm_min,
            local_time.tm_sec,
        });
        try stdout.print("  Date: {d}-{d:0>2}-{d:0>2}\n", .{
            local_time.tm_year + 1900,
            local_time.tm_mon + 1,
            local_time.tm_mday,
        });
    }

    // Example 2: C string manipulation
    try stdout.print("\n2. C String Functions:\n", .{});
    try demonstrateCStrings();

    // Example 3: C math functions
    try stdout.print("\n3. C Math Functions:\n", .{});
    try demonstrateCMath();

    // Example 4: C types compatibility
    try stdout.print("\n4. C Type Compatibility:\n", .{});
    try stdout.print("  c_int size: {d} bytes\n", .{@sizeOf(c_int)});
    try stdout.print("  c_long size: {d} bytes\n", .{@sizeOf(c_long)});
    try stdout.print("  c_char size: {d} bytes\n", .{@sizeOf(c_char)});

    const c_number: c_int = 42;
    const zig_number: i32 = c_number;
    try stdout.print("  C int -> Zig i32: {d}\n", .{zig_number});

    // Example 5: Calling conventions
    try stdout.print("\n5. Zig advantages over C:\n", .{});
    try stdout.print("  - No undefined behavior\n", .{});
    try stdout.print("  - No hidden control flow\n", .{});
    try stdout.print("  - No hidden memory allocations\n", .{});
    try stdout.print("  - Better error handling\n", .{});
    try stdout.print("  - Can call C code with zero overhead\n", .{});
    try stdout.print("  - Can be called from C (export functions)\n", .{});

    try stdout.print("\n=== Summary ===\n", .{});
    try stdout.print("Zig provides seamless C interop while improving safety!\n", .{});
}
