const std = @import("std");
const Io = std.Io;

const One = @import("day_one.zig");

const input = @embedFile("../dep/one_input.txt");

pub fn main(init: std.process.Init) !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    const one_ans = try One.solve(alloc, input);
    std.debug.print("Day one Part 1: {any}\n", .{one_ans.part1});
    std.debug.print("Day one Part 2: {any}\n\n", .{one_ans.part2});
    _ = init;
}


test "day 1 example" {
    const sample = "57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76";
    const res = try One.solve(std.testing.allocator, sample);
    try std.testing.expectEqual(@as(u64, 186276), res.part1);
    try std.testing.expectEqual(@as(u64, 193050), res.part2);

    std.debug.print("\n [1 - PASS] 2026 Day 1 passed!\n", .{});
}
