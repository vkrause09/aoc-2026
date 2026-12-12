const std = @import("std");

fn find_ins_count(token: []const u8) u64 {
    var ins_len: usize = 1;
    while (ins_len <= token.len) : (ins_len += 1) {
        var valid = true;

        // loop through each instruction position
        for (0..ins_len) |group| {
            var expected: ?u8 = null;

            // check barcode positions belonging to this group
            var position = group;
            while (position < token.len) : (position += ins_len) {
                // check token[position]
                const color = token[position];
                if (color == '?') continue;

                if (expected) |known_color| {
                    if (color != known_color) {
                        valid = false;
                    }
                } else {
                    expected = color;
                }
            }
            if (!valid) break;
        }

        if (valid) {
           return @intCast(ins_len);
            
        }
    }
    unreachable;
}

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct { part1: u64, part2: u64 } {
    var part1: u64 = 0;
    var part2: u64 = 0;

    // bank = "roygbv";
    // output[i] = instructions[i % k]
    // if barcode length is 8 and instruction of 3 here is what must be the same
    // index's [0, 3, 6], [1, 4, 7], [2, 5]
    // 0, 1, 2 | 3, 4, 5 | 6, 7
    //
    // given a barcode, can loop over increasing the mod
    // see if there are common colors in each group
    // for ex: mod 2 and length of 5
    //       ------ 
    //      | 0, 1 |
    //      | 2, 3 |
    //      | 4    |
    //       ------ 
    // so see if 0, 2, 4 have the same color (or ?) and 1 and 3 match.
    // if they do, that is the pattern, if not increase the mod

    var tokens = std.mem.tokenizeAny(u8, input, " \n\r\t");
    while (tokens.next()) |token| {
        part1 += find_ins_count(token);
    }

    var one_barcode: std.ArrayList(u8) = .empty;
    defer one_barcode.deinit(alloc);

    var lines = std.mem.tokenizeAny(u8, input, " \n\r\t");
    while (lines.next()) |line| {
        try one_barcode.appendSlice(alloc, line);
    }

    part2 = find_ins_count(one_barcode.items);

    return .{ .part1 = part1, .part2 = part2 };
}
