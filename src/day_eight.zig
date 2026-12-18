const std = @import("std");

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct {
    part1: []const u8,
    part2: []const u8,
} {
    var part1: []const u8 = "";
    var part2: []const u8 = "";

    // 1. tokenize it to get individual lines of
    //      - seed []const u8
    //      - start: usize
    //      - length: usize
    // 2. while (expanded <= start + length) with alogrithm for extending
    // the seed in var expanded
    // 3. expanded[start .. start + len] to get answer to pt 1

    var seed: []const u8 = "";
    var start: usize = 0;
    var length: usize = 0;

    var tokens = std.mem.tokenizeAny(u8, input, "\n");
    while (tokens.next()) |token| {
        if (std.mem.indexOf(u8, token, "Seed:")) |index| {
            const stripped = token[index + "Seed: ".len ..];
            seed = std.mem.trim(u8, stripped, " \n\r\t");
        } else if (std.mem.indexOf(u8, token, "Password start: ")) |index| {
            const stripped = token[index + "Password start: ".len ..];
            const trimmed = std.mem.trim(u8, stripped, " \n\r\t");
            start = try std.fmt.parseInt(usize, trimmed, 10);
        } else if (std.mem.indexOf(u8, token, "Password length: ")) |index| {
            const stripped = token[index + "Password length: ".len ..];
            const trimmed = std.mem.trim(u8, stripped, " \n\r\t");
            length = try std.fmt.parseInt(usize, trimmed, 10);
        }
    }

    var step: usize = 1;
    var expanded: std.ArrayList(u8) = .empty;
    defer expanded.deinit(alloc);
    var reversed: std.ArrayList(u8) = .empty;
    defer reversed.deinit(alloc);

    try expanded.appendSlice(alloc, seed);

    while (expanded.items.len < start + length) {
        const slice = expanded.items[step - 1 .. step + step - 1];
        var i = slice.len;
        while (i > 0) {
            try reversed.append(alloc, slice[i - 1]);
            i -= 1;
        }
        try expanded.appendSlice(alloc, reversed.items);

        step += 1;
        reversed.clearRetainingCapacity();
    }

    part1 = try alloc.dupe(u8, expanded.items[start - 1 .. start + length - 1]);

    // part 2

    const new_start = start + 100000000000000;
    expanded.clearRetainingCapacity();
    step = 0;
    var step_length: usize = 0;
    while (step_length <= new_start + length - 1) {
        step += 1;
        step_length = seed.len + (step * (step + 1)) / 2;
    }

    for (new_start..new_start + length) |i| {
        var p = i;
        var final_step = step;
        while (p > seed.len) {
            const L = seed.len + final_step * (final_step - 1) / 2;
            if (p > L) {
                p = 2 * final_step - (p - L);
            }
            final_step -= 1;
        }
        try expanded.append(alloc, seed[p - 1]);
    }

    part2 = try alloc.dupe(u8, expanded.items);

    return .{
        .part1 = part1,
        .part2 = part2,
    };
}
