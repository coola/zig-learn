// Example 2: Zig's powerful error handling system
// Errors are values in Zig, and must be explicitly handled

const std = @import("std");

// Define custom error set
const FileError = error{
    FileNotFound,
    PermissionDenied,
    InvalidFormat,
};

const MathError = error{
    DivisionByZero,
    Overflow,
    NegativeSquareRoot,
};

/// Safe division that returns an error on division by zero
fn safeDivide(a: i32, b: i32) MathError!i32 {
    if (b == 0) return MathError.DivisionByZero;
    return @divTrunc(a, b);
}

/// Safe square root for positive numbers
fn safeSquareRoot(n: f64) MathError!f64 {
    if (n < 0) return MathError.NegativeSquareRoot;
    return @sqrt(n);
}

/// Parse a number from string, with custom error handling
fn parseNumber(str: []const u8) !i32 {
    if (str.len == 0) return error.InvalidInput;

    var result: i32 = 0;
    var negative = false;
    var start: usize = 0;

    if (str[0] == '-') {
        negative = true;
        start = 1;
    }

    for (str[start..]) |c| {
        if (c < '0' or c > '9') return error.InvalidCharacter;
        result = result * 10 + @as(i32, c - '0');
    }

    return if (negative) -result else result;
}

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    try stdout.print("=== Zig Error Handling Example ===\n\n", .{});

    // Example 1: Safe division with error handling
    try stdout.print("1. Safe Division:\n", .{});

    const result1 = safeDivide(10, 2) catch |err| {
        try stdout.print("  Error: {s}\n", .{@errorName(err)});
        return err;
    };
    try stdout.print("  10 / 2 = {d}\n", .{result1});

    const result2 = safeDivide(10, 0) catch |err| {
        try stdout.print("  10 / 0 = Error: {s}\n", .{@errorName(err)});
        0 // Return default value on error
    };
    _ = result2;

    // Example 2: Square root with error handling
    try stdout.print("\n2. Safe Square Root:\n", .{});

    if (safeSquareRoot(16.0)) |val| {
        try stdout.print("  sqrt(16.0) = {d:.2}\n", .{val});
    } else |err| {
        try stdout.print("  Error: {s}\n", .{@errorName(err)});
    }

    if (safeSquareRoot(-4.0)) |val| {
        try stdout.print("  sqrt(-4.0) = {d:.2}\n", .{val});
    } else |err| {
        try stdout.print("  sqrt(-4.0) = Error: {s}\n", .{@errorName(err)});
    }

    // Example 3: Parsing with error handling
    try stdout.print("\n3. String to Number Parsing:\n", .{});

    const test_strings = [_][]const u8{ "123", "-456", "78a9", "" };

    for (test_strings) |str| {
        if (parseNumber(str)) |num| {
            try stdout.print("  '{s}' -> {d}\n", .{ str, num });
        } else |err| {
            try stdout.print("  '{s}' -> Error: {s}\n", .{ str, @errorName(err) });
        }
    }

    // Example 4: Error unions and optionals
    try stdout.print("\n4. Combining errors with optionals:\n", .{});
    try stdout.print("  Errors are explicit and must be handled!\n", .{});
    try stdout.print("  No hidden exceptions or null pointer crashes.\n", .{});
}
