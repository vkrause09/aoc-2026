const std = @import("std");

const test_data = @embedFile("test_cases.json");

const One = @import("day_one.zig");
const Two = @import("day_two.zig");
const Three = @import("day_three.zig");
const Four = @import("day_four.zig");
const Five = @import("day_five.zig");
const Six = @import("day_six.zig");
const Seven = @import("day_seven.zig");
const Eight = @import("day_eight.zig");

const TestCase = struct {
    name: []const u8,
    input: []const u8,
    expected_part1: ?std.json.Value = null,
    expected_part2: ?std.json.Value = null,
};

const TestData = struct {
    day_one: []const TestCase,
    day_two: []const TestCase,
    day_three: []const TestCase,
    day_four: []const TestCase,
    day_five: []const TestCase,
    day_six: []const TestCase,
    day_seven: []const TestCase,
    day_eight: []const TestCase,
};

const Color = struct {
    const reset = "\x1b[0m";
    const green = "\x1b[32m";
    const red = "\x1b[31m";
    const cyan = "\x1b[36m";
    const yellow = "\x1b[33m";
};

fn loadTestData(allocator: std.mem.Allocator) !std.json.Parsed(TestData) {
    return try std.json.parseFromSlice(
        TestData,
        allocator,
        test_data,
        .{ .allocate = .alloc_always },
    );
}

fn matchesJson(comptime T: type, actual: T, expected: std.json.Value) bool {
    switch (@typeInfo(T)) {
        .int, .comptime_int => {
            return switch (expected) {
                .integer => |value| actual == value,
                else => false,
            };
        },
        .pointer => |info| {
            if (info.size == .slice and info.child == u8) {
                return switch (expected) {
                    .string => |value| std.mem.eql(u8, actual, value),
                    else => false,
                };
            }
            @compileError("Unsupported pointer type in test answer");
        },
        .@"struct" => |info| {
            const object = switch (expected) {
                .object => |value| value,
                else => return false,
            };

            inline for (info.field_names, info.field_types) |field_name, field_type| {
                const expected_field = object.get(field_name) orelse return false;

                if (!matchesJson(
                    field_type,
                    @field(actual, field_name),
                    expected_field,
                )) {
                    return false;
                }
            }

            return true;
        },
        else => @compileError("Unsupported test answer type"),
    }
}

fn runTests(
    day: []const u8,
    cases: []const TestCase,
    comptime solve: anytype,
) !struct { passed: usize, failed: usize } {
    var passed: usize = 0;
    var failed: usize = 0;

    std.debug.print("\n{s}{s}{s}\n", .{ Color.cyan, day, Color.reset });

    for (cases) |case| {
        var arena = std.heap.ArenaAllocator.init(std.testing.allocator);
        defer arena.deinit();
        const allocator = arena.allocator();
        const result = try solve(allocator, case.input);
        var test_passed = true;
        var part1_fail = false;
        var part1_expected: ?std.json.Value = null;
        var part2_fail = false;
        var part2_expected: ?std.json.Value = null;

        if (case.expected_part1) |expected| {
            if (!matchesJson(@TypeOf(result.part1), result.part1, expected)) {
                test_passed = false;
                part1_fail = true;
                part1_expected = expected;
            }
        }

        if (case.expected_part2) |expected| {
            if (!matchesJson(@TypeOf(result.part2), result.part2, expected)) {
                test_passed = false;
                part2_fail = true;
                part2_expected = expected;
            }
        }

        if (test_passed) {
            passed += 1;
            std.debug.print(
                "  {s}[PASS]{s} {s}\n",
                .{ Color.green, Color.reset, case.name },
            );
        } else {
            failed += 1;
            std.debug.print(
                "  {s}[FAIL]{s} {s}\n",
                .{ Color.red, Color.reset, case.name },
            );
        }
        if (part1_fail) {
            std.debug.print(
                "           --- Part 1 - Expected: {any}, Got: {any}\n",
                .{ part1_expected.?, result.part1 },
            );
        }
        if (part2_fail) {
            std.debug.print(
                "           --- Part 2 - Expected: {any}, Got: {any}\n",
                .{ part2_expected.?, result.part2 },
            );
        }
    }

    if (failed == 0) {
        std.debug.print(
            "{s}{s} - PASS{s} ({d}/{d})\n",
            .{ Color.green, day, Color.reset, passed, passed + failed },
        );
    } else {
        std.debug.print(
            "{s}{s} - FAIL{s} ({d}/{d})\n",
            .{ Color.red, day, Color.reset, passed, passed + failed },
        );
    }

    return .{ .passed = passed, .failed = failed };
}

pub fn all() !void {
    const parsed = try loadTestData(std.testing.allocator);
    defer parsed.deinit();

    var passed: usize = 0;
    var failed: usize = 0;

    const day_one = try runTests("Day 1", parsed.value.day_one, One.solve);
    const day_two = try runTests("Day 2", parsed.value.day_two, Two.solve);
    const day_three = try runTests("Day 3", parsed.value.day_three, Three.solve);
    const day_four = try runTests("Day 4", parsed.value.day_four, Four.solve);
    const day_five = try runTests("Day 5", parsed.value.day_five, Five.solve);
    const day_six = try runTests("Day 6", parsed.value.day_six, Six.solve);
    const day_seven = try runTests("Day 7", parsed.value.day_seven, Seven.solve);
    const day_eight = try runTests("Day 8", parsed.value.day_eight, Eight.solve);

    passed += day_one.passed + day_two.passed + day_three.passed + day_four.passed + day_five.passed + day_six.passed + day_seven.passed + day_eight.passed;
    failed += day_one.failed + day_two.failed + day_three.failed + day_four.failed + day_five.failed + day_six.failed + day_seven.failed + day_eight.failed;

    std.debug.print(
        "\n=========================================================\n",
        .{},
    );
    std.debug.print("Passed: {d} | Failed: {d}\n", .{ passed, failed });
    std.debug.print(
        "=========================================================\n",
        .{},
    );

    if (failed > 0) return error.TestFailed;
}
