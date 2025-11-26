const std = @import("std");
const builtin = @import("builtin");
const x86 = @import("std").Target.x86;

// Helper function to check for a specific CPU feature.
fn hasFeature(features: std.Target.Cpu.Feature.Set, feature_enum: anytype) bool {
    return features.isEnabled(@intFromEnum(feature_enum));
}

pub fn main() !void {
    const features = builtin.target.cpu.features;

    std.debug.print("CPU Arch: {s}\n", .{@tagName(builtin.target.cpu.arch)});
    std.debug.print("CPU Model: {s}\n", .{builtin.target.cpu.model.name});
    std.debug.print("CPU Features:\n", .{});

    // Iterate through all possible features and check if they are enabled.
    inline for (std.meta.tags(x86.Feature)) |feature_val| {
        if (hasFeature(features, feature_val)) {
            std.debug.print("  {s}\n", .{@tagName(feature_val)});
        }
    }
}
