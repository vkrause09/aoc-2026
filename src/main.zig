const std = @import("std");
const Io = std.Io;

const tests = @import("test.zig");
const One = @import("day_one.zig");
const Two = @import("day_two.zig");
const Three = @import("day_three.zig");
const Four = @import("day_four.zig");
const Five = @import("day_five.zig");
const Six = @import("day_six.zig");
const Seven = @import("day_seven.zig");
const Eight = @import("day_eight.zig");

const one_input = @embedFile("./imports/one_input.txt");
const two_input = @embedFile("./imports/two_input.txt");
const three_input = @embedFile("./imports/three_input.txt");
const four_input = @embedFile("./imports/four_input.txt");
const five_input = @embedFile("./imports/five_input.txt");
const six_input = @embedFile("./imports/six_input.txt");
const seven_input = @embedFile("./imports/seven_input.txt");
const eight_input = @embedFile("./imports/eight_input.txt");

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
    std.debug.print("\n** DAY 1 **\n", .{});
    std.debug.print("Day One Part 1: {any}\n", .{one_ans.part1});
    std.debug.print("Day One Part 2: {any}\n", .{one_ans.part2});

    // day two
    const two_ans = try Two.solve(alloc, two_input);
    std.debug.print("\n** DAY 2 **\n", .{});
    std.debug.print("Day Two Part 1: {any}\n", .{two_ans.part1});
    std.debug.print("Day Two Part 2: {any}\n", .{two_ans.part2});

    // day three
    const three_ans = try Three.solve(alloc, three_input);
    std.debug.print("\n** DAY 3 **\n", .{});
    std.debug.print("Day Three Part 1: {any}\n", .{three_ans.part1});
    std.debug.print("Day Three Part 2: {any}\n", .{three_ans.part2});

    // day four
    const four_ans = try Four.solve(alloc, four_input);
    std.debug.print("\n** DAY 4 **\n", .{});
    std.debug.print("Day Four Part 1: {any}\n", .{four_ans.part1});
    std.debug.print("Day Four Part 2: {any}\n", .{four_ans.part2});

    // day five
    const five_ans = try Five.solve(alloc, five_input);
    std.debug.print("\n** DAY 5 **\n", .{});
    std.debug.print("Day Five Part 1: {any}\n", .{five_ans.part1});
    std.debug.print("Day Five Part 2: {any}\n", .{five_ans.part2});

    // day six
    const six_ans = try Six.solve(alloc, six_input);
    std.debug.print("\n** DAY 6 **\n", .{});
    std.debug.print("Day Six Part 1: {any}\n", .{six_ans.part1});
    std.debug.print("Day Six Part 2: {d},{d}\n", .{six_ans.part2.x, six_ans.part2.y});
    _ = init;

    // day seven
    const seven_ans = try Seven.solve(alloc, seven_input);
    std.debug.print("\n** DAY 7 **\n", .{});
    std.debug.print("Day Seven Part 1: {d},{d}\n", .{seven_ans.part1.x, seven_ans.part1.y});
    std.debug.print("Day Seven Part 2: {d},{d}\n", .{seven_ans.part2.x, seven_ans.part2.y});
    _ = init;

    // day eight
    const eight_ans = try Eight.solve(alloc, eight_input);
    defer alloc.free(eight_ans.part1);
    defer alloc.free(eight_ans.part2);
    std.debug.print("\n** DAY 8 **\n", .{});
    std.debug.print("Day Eight Part 1: {s}\n", .{eight_ans.part1});
    std.debug.print("Day Eight Part 2: {s}\n", .{eight_ans.part2});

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
        .{ green, reset, name },
    );
    return true;
}

test "Advent of Code Test Suite" {
    const TestEntry = struct {
        name: []const u8,
        testy: *const fn () anyerror!void,
    };

    const test_suite = [_]TestEntry{
        .{ .name = "Advent of Code", .testy = tests.all },
    };

    var passed: usize = 0;
    var failed: usize = 0;

    std.debug.print("\n{s}Running Advent of Code Tests{s}\n\n", .{ cyan, reset });

    inline for (test_suite) |entry| {
        if (reportTest(entry.name, entry.testy)) {
            passed += 1;
        } else {
            failed += 1;
        }
    }
}
