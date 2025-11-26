const std = @import("std");
const builtin = @import("builtin");
const x86 = @import("std").Target.x86; // Import x86-specific features

var lcg_state: u64 = 0;

fn next_random() u8 {
    lcg_state = (lcg_state *% 1103) +% 15;
    return std.math.cast(u8, lcg_state % 100) orelse 0;
}

pub fn main() !void {
    lcg_state = 1234567890; // Fixed seed for reproducibility without time dependency
    const VECTOR_COUNT: usize = 100_000_000;
    const ELEMENTS_PER_VECTOR: usize = 8;

    const features = builtin.target.cpu.features;

    std.debug.print("Checking for AVX CPU feature:\n", .{});

    if (features.isEnabled(@intFromEnum(x86.Feature.avx))) {
        std.debug.print("  AVX is ENABLEED. Performing AVX-optimized task...\n", .{});

        const Vec = @Vector(ELEMENTS_PER_VECTOR, u8);
        var total_sum: u64 = 0;

        for (0..VECTOR_COUNT) |_| {
            var a_array: [ELEMENTS_PER_VECTOR]u8 = undefined;
            var b_array: [ELEMENTS_PER_VECTOR]u8 = undefined;
            for (0..ELEMENTS_PER_VECTOR) |i| {
                a_array[i] = next_random();
                b_array[i] = next_random();
            }
            const a: Vec = a_array;
            const b: Vec = b_array;

            const c = a + b;
            for (0..ELEMENTS_PER_VECTOR) |i| {
                total_sum += @as(u64, c[i]);
            }
        }

        std.debug.print("  AVX calculation completed for {d} vectors.\n", .{VECTOR_COUNT});
        std.debug.print("  Total accumulated sum (AVX): {d}\n", .{total_sum});
    } else {
        std.debug.print("  AVX is DISABLED. Performing generic scalar task...\n", .{});

        var total_sum: u64 = 0;

        for (0..VECTOR_COUNT) |_| {
            for (0..ELEMENTS_PER_VECTOR) |_| {
                const a = next_random();
                const b = next_random();
                const c = a + b;
                total_sum += @as(u64, c); // Accumulate the sum of each scalar addition
            }
        }

        std.debug.print("  Scalar calculation completed for {d} vectors (equivalent).\n", .{VECTOR_COUNT});
        std.debug.print("  Total accumulated sum (Scalar): {d}\n", .{total_sum});
    }

    std.debug.print("Program finished.\n", .{});
}
