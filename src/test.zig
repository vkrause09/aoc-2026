const std = @import("std");

const One = @import("day_one.zig");
const Two = @import("day_two.zig");
const Three = @import("day_three.zig");
const Four = @import("day_four.zig");

pub fn one() !void {
    const sample = "57 57 55 57 76 78 57 45 43 78 43 76 43 78 57 45 57 76 43 43 76";

    const res = try One.solve(std.testing.allocator, sample);

    try std.testing.expectEqual(@as(u64, 186276), res.part1);
    try std.testing.expectEqual(@as(u64, 193050), res.part2);
}

pub fn two() !void {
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

pub fn three() !void {
    // contain 1
    const sample1 =
        \\#...#
        \\.....
        \\.....
        \\.....
        \\#...#
    ;
    const sample2 =
        \\.#..#
        \\.....
        \\.....
        \\.#..#
        \\.....
    ;
    const sample3 =
        \\.....
        \\.....
        \\.##..
        \\.##..
        \\.....
    ;
    const sample4 =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;

    // contain 2
    const sample5 =
        \\#..#
        \\.##.
        \\.##.
        \\#..#
    ;
    const sample6 =
        \\#...#
        \\.....
        \\..#.#
        \\.....
        \\#.#.#
    ;
    const sample7 =
        \\#...#..
        \\.......
        \\..#...#
        \\.......
        \\#...#..
        \\.......
        \\..#...#
    ;
    const sample8 =
        \\.##..
        \\.##.#
        \\.....
        \\#.##.
        \\..##.
    ;

    // contains 5
    const sample9 =
        \\#.#.#
        \\.....
        \\#.#.#
        \\.....
        \\#.#.#
    ;

    // contains 30
    const sample10 =
        \\#####
        \\#####
        \\#####
        \\#####
        \\#####
    ;

    // Part 2
    // contains 1
    const sample11 = sample1;
    const sample12 =
        \\.#...
        \\....#
        \\.....
        \\#....
        \\...#.
    ;
    const sample13 =
        \\..#..
        \\.....
        \\#...#
        \\.....
        \\..#..
    ;
    const sample14 =
        \\....#..
        \\.......
        \\#......
        \\.......
        \\......#
        \\.......
        \\..#....
    ;

    // contains 6
    const sample15 =
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
        \\.......
        \\.......
        \\#..#..#
    ;
    const sample16 =
        \\..#....
        \\....#..
        \\.#....#
        \\...#...
        \\#....#.
        \\..#....
        \\....#..
    ;

    // contains 5
    const sample17 =
        \\#.###
        \\.##.#
        \\##.##
        \\.#.#.
        \\.##.#
    ;

    // contains 196
    const sample18 =
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
        \\#######
    ;

    // part 1
    const res1 = try Three.solve(std.testing.allocator, sample1);
    const res2 = try Three.solve(std.testing.allocator, sample2);
    const res3 = try Three.solve(std.testing.allocator, sample3);
    const res4 = try Three.solve(std.testing.allocator, sample4);
    const res5 = try Three.solve(std.testing.allocator, sample5);
    const res6 = try Three.solve(std.testing.allocator, sample6);
    const res7 = try Three.solve(std.testing.allocator, sample7);
    const res8 = try Three.solve(std.testing.allocator, sample8);
    const res9 = try Three.solve(std.testing.allocator, sample9);
    const res10 = try Three.solve(std.testing.allocator, sample10);

    // contain 1
    try std.testing.expectEqual(@as(u64, 1), res1.part1);
    try std.testing.expectEqual(@as(u64, 1), res2.part1);
    try std.testing.expectEqual(@as(u64, 1), res3.part1);
    try std.testing.expectEqual(@as(u64, 1), res4.part1);

    // contain 2
    try std.testing.expectEqual(@as(u64, 2), res5.part1);
    try std.testing.expectEqual(@as(u64, 2), res6.part1);
    try std.testing.expectEqual(@as(u64, 2), res7.part1);
    try std.testing.expectEqual(@as(u64, 2), res8.part1);

    // contain 5 and 30
    try std.testing.expectEqual(@as(u64, 5), res9.part1);
    try std.testing.expectEqual(@as(u64, 30), res10.part1);

    // Part 2
    const res11 = try Three.solve(std.testing.allocator, sample11);
    const res12 = try Three.solve(std.testing.allocator, sample12);
    const res13 = try Three.solve(std.testing.allocator, sample13);
    const res14 = try Three.solve(std.testing.allocator, sample14);
    const res15 = try Three.solve(std.testing.allocator, sample15);
    const res16 = try Three.solve(std.testing.allocator, sample16);
    const res17 = try Three.solve(std.testing.allocator, sample17);
    const res18 = try Three.solve(std.testing.allocator, sample18);

    // contain 1
    try std.testing.expectEqual(@as(u64, 1), res11.part2);
    try std.testing.expectEqual(@as(u64, 1), res12.part2);
    try std.testing.expectEqual(@as(u64, 1), res13.part2);
    try std.testing.expectEqual(@as(u64, 1), res14.part2);

    // contain 6
    try std.testing.expectEqual(@as(u64, 6), res15.part2);
    try std.testing.expectEqual(@as(u64, 6), res16.part2);

    //contain 5 and 196
    try std.testing.expectEqual(@as(u64, 5), res17.part2);
    try std.testing.expectEqual(@as(u64, 196), res18.part2);
}

pub fn four() !void {
    // part 1
    const sample1 = "o??v???y";
    const sample2 = "??bg?v??";
    const sample3 = "??b?????";
    const sample4 = "????????";
    const sample5 = "rgbrgbrgbr";
    const sample6 = "?rv";
    
    // part 2
    const sample7 = 
        \\rro??
        \\?g
        \\?g???
        \\??r?????
        \\??g?
        \\??
        \\yy?v?o
        \\???v
        \\b?g??
        \\?y??v?or
        \\????r?o
        \\??
        \\?????
        \\?r??v?r
    ;

    const res1 = try Four.solve(std.testing.allocator, sample1);
    const res2 = try Four.solve(std.testing.allocator, sample2);
    const res3 = try Four.solve(std.testing.allocator, sample3);
    const res4 = try Four.solve(std.testing.allocator, sample4);
    const res5 = try Four.solve(std.testing.allocator, sample5);
    const res6 = try Four.solve(std.testing.allocator, sample6);
    const res7 = try Four.solve(std.testing.allocator, sample7);

    try std.testing.expectEqual(@as(u64, 5), res1.part1);
    try std.testing.expectEqual(@as(u64, 4), res2.part1);
    try std.testing.expectEqual(@as(u64, 1), res3.part1);
    try std.testing.expectEqual(@as(u64, 1), res4.part1);
    try std.testing.expectEqual(@as(u64, 3), res5.part1);
    try std.testing.expectEqual(@as(u64, 2), res6.part1);
    try std.testing.expectEqual(@as(u64, 16), res7.part2);
}
