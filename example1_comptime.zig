// Example 1: Compile-time computation and metaprogramming
// Zig can execute code at compile time using 'comptime'

const std = @import("std");

/// Fibonacci calculation at compile time
fn fibonacci(comptime n: u32) u64 {
    if (n <= 1) return n;
    return fibonacci(n - 1) + fibonacci(n - 2);
}

/// Generate a lookup table at compile time
fn generateFibTable(comptime size: usize) [size]u64 {
    var table: [size]u64 = undefined;
    for (0..size) |i| {
        table[i] = fibonacci(@intCast(i));
    }
    return table;
}

/// Check if a number is prime at compile time
fn isPrime(comptime n: u32) bool {
    if (n < 2) return false;
    if (n == 2) return true;
    if (n % 2 == 0) return false;

    var i: u32 = 3;
    while (i * i <= n) : (i += 2) {
        if (n % i == 0) return false;
    }
    return true;
}

pub fn main() !void {
    const stdout = std.io.getStdOut().writer();

    try stdout.print("=== Zig Compile-time Computation Example ===\n\n", .{});

    // These are computed at COMPILE TIME - zero runtime cost!
    const fib_10 = comptime fibonacci(10);
    const fib_20 = comptime fibonacci(20);
    const fib_30 = comptime fibonacci(30);

    try stdout.print("Fibonacci numbers (computed at compile time):\n", .{});
    try stdout.print("  fib(10) = {d}\n", .{fib_10});
    try stdout.print("  fib(20) = {d}\n", .{fib_20});
    try stdout.print("  fib(30) = {d}\n", .{fib_30});

    // Generate entire lookup table at compile time
    const fib_table = comptime generateFibTable(15);
    try stdout.print("\nFibonacci lookup table (15 elements):\n  ", .{});
    for (fib_table, 0..) |val, i| {
        try stdout.print("{d}", .{val});
        if (i < fib_table.len - 1) try stdout.print(", ", .{});
    }
    try stdout.print("\n", .{});

    // Compile-time prime checking
    try stdout.print("\nPrime number checks (compile time):\n", .{});
    comptime var num: u32 = 2;
    inline while (num <= 20) : (num += 1) {
        if (comptime isPrime(num)) {
            try stdout.print("  {d} is prime\n", .{num});
        }
    }

    try stdout.print("\nAll computations above were done at COMPILE TIME!\n", .{});
}
