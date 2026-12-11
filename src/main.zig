const std = @import("std");
const Io = std.Io;

const One = @import("day_one.zig");
const Two = @import("day_two.zig");

const one_input = @embedFile("./imports/one_input.txt");
const two_input = @embedFile("./imports/two_input.txt");

const green = "\x1b[32m";
const red = "\x1b[31m";
const cyan = "\x1b[36m";
const reset = "\x1b[0m";

pub fn main(init: std.process.Init) !void {
    var gpa: std.heap.DebugAllocator(.{}) = .init;
    defer _ = gpa.deinit();
    const alloc = gpa.allocator();

    // day one
    const one_ans = try One.solve(alloc, one_input);
    std.debug.print("\n**DAY 1 **\n", .{});
    std.debug.print("Day One Part 1: {any}\n", .{one_ans.part1});
    std.debug.print("Day One Part 2: {any}\n", .{one_ans.part2});

    // day two
    const two_ans = try Two.solve(alloc, two_input);
    std.debug.print("\n**DAY 2 **\n", .{});
    std.debug.print("Day Two Part 1: {any}\n", .{two_ans.part1});
    std.debug.print("Day Two Part 2: {any}\n", .{two_ans.part2});

    _ = init;
}

fn reportTest(comptime name: []const u8, test_fn: anytype) bool {
    test_fn() catch |err| {
        std.debug.print(
            "{s}[FAIL]{s} {s} ({s})\n",
            .{ red, reset, name, @errorName(err) },
        );
        return false;
    };

    std.debug.print(
        "{s}[PASS]{s} {s}\n",
        .{ green, reset, name},
    );
    return true;
}


fn dayOneTest() !void {
    const sample = "57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76";

    const res = try One.solve(std.testing.allocator, sample);

    try std.testing.expectEqual(@as(u64, 186276), res.part1);
    try std.testing.expectEqual(@as(u64, 193050), res.part2);
}

fn dayTwoTest() !void {
    // part 1
    const sample1 = "roygbv";
    const sample2 = "vbgyor";
    const sample3 = "vvvvvv";
    
    //part 2
    const sample4 = "vrvbvg";
    const sample5 = "groovyyoyo";
    const sample6 = "roygbvroygbvroygbv";

    //part 1
    const res1 = try Two.solve(std.testing.allocator, sample1);
    const res2 = try Two.solve(std.testing.allocator, sample2);
    const res3 = try Two.solve(std.testing.allocator, sample3);

    //part 2
    const res4 = try Two.solve(std.testing.allocator, sample4);
    const res5 = try Two.solve(std.testing.allocator, sample5);
    const res6 = try Two.solve(std.testing.allocator, sample6);

    try std.testing.expectEqual(@as(u64, 11), res1.part1);
    try std.testing.expectEqual(@as(u64, 30), res2.part1);
    try std.testing.expectEqual(@as(u64, 35), res3.part1);
    try std.testing.expectEqual(@as(u64, 33), res4.part2);
    try std.testing.expectEqual(@as(u64, 55), res5.part2);
    try std.testing.expectEqual(@as(u64, 103), res6.part2);

}


test "Advent of Code Test Suite" {
    var passed: usize = 0;
    var failed: usize = 0;

    std.debug.print("\n{s}Running Advent of Code Tests{s}\n\n", .{ cyan, reset });

    if (reportTest("Day 1", dayOneTest)) {
        passed += 1;
    } else {
        failed += 1;
    }

    if (reportTest("Day 2", dayTwoTest)) {
        passed += 1;
    } else {
        failed += 1;
    }

    std.debug.print("\n=========================================================\n", .{});
    std.debug.print("{s}Passed: {d}{s} | {s}Failed: {d}{s}\n", 
        .{ green, passed, reset, red, failed, reset }
    );

    std.debug.print("\n=========================================================\n", .{});

    if (failed > 0) {
        return error.TestFailed;
    }
}







