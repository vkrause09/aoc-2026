const std = @import("std");

fn find_distance(pattern: []const u8, input: []const u8) u64 {
    var distance_traveled: u64 = 0;
    var previous_index: usize = 0;

    // pattern = (end - start + 6) % 6

    for (input) |letter| {
        const index = std.mem.indexOfScalar(u8, pattern, letter) orelse continue;
        const traveled: u64 = (index + 6 - previous_index) % 6;
        previous_index = index;
        distance_traveled += if (traveled == 0) 6 else traveled;
    }

    return distance_traveled;
}

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct { part1: u64, part2: u64 } {
    _ = alloc;
    var counts: [6]u64 = @splat(0);
    const pattern: []const u8 = "roygbv";

    const default_distance = find_distance(pattern, input);

    for (input) |letter| {
        const index = std.mem.indexOfScalar(u8, pattern, letter) orelse continue;
        counts[index] += 1;
    }

    var remaining: u64 = 0;

    for (counts) |count| {
        remaining += count;
    }

    var previous_index: usize = 0;
    var optimized_distance: u64 = 0;

    while (remaining > 0) {
        var best_index: usize = 0;
        var best_distance: u64 = 0;

        // best color
        for (counts, 0..) |count, i| {
            if (count > 0) {
                const raw: u64 = (i + 6 - previous_index) % 6;
                const traveled: u64 = if (raw == 0) 6 else raw;
                if (traveled >= best_distance) {
                    best_index = i;
                    best_distance = traveled;
                }
            }
        }

        counts[best_index] -= 1;
        optimized_distance += best_distance;
        previous_index = best_index;
        remaining -= 1;
    }

    return .{
        .part1 = default_distance,
        .part2 = optimized_distance,
    };
}
