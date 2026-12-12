const std = @import("std");

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct { part1: u64, part2: u64 } {
    var part1: u64 = 0;
    var part2: u64 = 0;

    var row_count: usize = 0;
    var col_count: usize = 0;
    var positions: std.ArrayList(u64) = .empty;
    defer positions.deinit(alloc);

    var slice = std.mem.splitScalar(u8, input, '\n');
    while (slice.next()) |row| {
        const clean_row = std.mem.trimEnd(u8, row, "\r");
        if (clean_row.len > col_count) {
            col_count = clean_row.len;
        }
        row_count += 1;
    }

    var rows_again = std.mem.splitScalar(u8, input, '\n');
    var y: usize = 0;
    while (rows_again.next()) |row| {
        const clean_row = std.mem.trimEnd(u8, row, "\r");
        for (0..clean_row.len) |x| {
            if (clean_row[x] == '#') {
                const position: u64 = y * col_count + x;
                try positions.append(alloc, position);
            }
        }
        y += 1;
    }

    //  Part 1
    //  x = position % col_count
    //  y = position / col_count
    //  pos = y * col_count + x

    for (positions.items, 0..) |top_left, i| {
        const top_left_x = top_left % col_count;
        const top_left_y = top_left / col_count;

        for (positions.items[i + 1 ..]) |top_right| {
            const top_right_x = top_right % col_count;
            const top_right_y = top_right / col_count;

            if (top_left_y == top_right_y) {
                const dist = top_right_x - top_left_x;

                if (top_left_y + dist >= row_count) continue;

                const bot_left_pos = (top_left_y + dist) * col_count + top_left_x;
                const bot_right_pos = bot_left_pos + dist;

                const found_bot_left = std.mem.indexOfScalar(u64, positions.items, bot_left_pos) != null;
                const found_bot_right = std.mem.indexOfScalar(u64, positions.items, bot_right_pos) != null;

                if (found_bot_left and found_bot_right) {
                    part1 += 1;
                }
            } else continue;
        }
    }

    // part 2
    //
    // AB = (dx, dy)
    // AC = (-dy, dx)
    // C = B + AD
    //
    // A = (x, y)
    // B = (x + dx, y + dy)
    // C = (x - dy, y + dx)
    // D = (x + dx - dy, y + dy + dx)

    for (positions.items, 0..) |A, i| {
        const A_x: isize = @intCast(A % col_count);
        const A_y: isize = @intCast(A / col_count);

        for (positions.items[i + 1 ..]) |B| {
            const B_x: isize = @intCast(B % col_count);
            const B_y: isize = @intCast(B / col_count);
            const dx = B_x - A_x;
            const dy = B_y - A_y;

            const C_x = A_x - dy;
            const C_y = A_y + dx;

            const D_x = B_x - dy;
            const D_y = B_y + dx;

            if (C_x < 0 or C_x >= col_count or C_y < 0 or C_y >= row_count) continue;
            if (D_x < 0 or D_x >= col_count or D_y < 0 or D_y >= row_count) continue;

            // pos = y * col_count + x
            const C: u64 = @intCast(C_y * @as(isize, @intCast(col_count)) + C_x);
            const D: u64 = @intCast(D_y * @as(isize, @intCast(col_count)) + D_x);

            if (C < A or D < A) continue;

            const found_C = std.mem.indexOfScalar(u64, positions.items, C) != null;
            const found_D = std.mem.indexOfScalar(u64, positions.items, D) != null;

            if (found_C and found_D) {
                part2 += 1;
            }
        }
    }

    return .{ .part1 = part1, .part2 = part2 };
}
