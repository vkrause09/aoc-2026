const std = @import("std");

const Operations = union(enum) { absolute: struct { target: []const u8, coordinates: Coordinates }, relative: struct { target: []const u8, ref: []const u8, coordinates: Coordinates }, between: struct { target: []const u8, ref_a: []const u8, ref_b: []const u8 } };

const Coordinates = struct {
    x: i64,
    y: i64,
};

fn categorize(token: []const u8) !Operations {
    if (std.mem.indexOf(u8, token, " at ")) |index| {
        // absolute
        const is_index = std.mem.indexOf(u8, token, " is ") orelse
            return error.invalidPoint;
        const target = token[0..is_index];
        const cleaned = std.mem.trim(u8, token[index + " at ".len ..], " \n\r\t");
        const comma_index = std.mem.indexOfScalar(u8, cleaned, ',') orelse
            return error.invalidPoint;
        const first_coord = try std.fmt.parseInt(i64, cleaned[0..comma_index], 10);
        const second_coord = try std.fmt.parseInt(i64, cleaned[comma_index + 1 ..], 10);

        return .{ .absolute = .{ .target = target, .coordinates = .{
            .x = first_coord,
            .y = second_coord,
        } } };
    } else if (std.mem.indexOfScalar(u8, token, '+') != null or
        std.mem.indexOfScalar(u8, token, '-') != null)
    {
        // relative
        const is_index = std.mem.indexOf(u8, token, " is ") orelse
            return error.invalidPoint;
        const target = token[0..is_index];
        const from_index = std.mem.indexOf(u8, token, " from ") orelse
            return error.invalidPoint;
        const ref = std.mem.trim(u8, token[from_index + " from ".len ..], " \r\n\t");
        const cleaned = token[target.len + " is ".len .. from_index];
        const comma_index = std.mem.indexOfScalar(u8, cleaned, ',') orelse
            return error.invalidPoint;
        const coords: Coordinates = .{
            .x = try std.fmt.parseInt(i64, cleaned[0..comma_index], 10),
            .y = try std.fmt.parseInt(i64, cleaned[comma_index + 1 ..], 10),
        };

        return .{ .relative = .{
            .target = target,
            .ref = ref,
            .coordinates = coords,
        } };
    } else if (std.mem.indexOf(u8, token, " between ")) |index| {
        // between
        const is_index = std.mem.indexOf(u8, token, " is ") orelse
            return error.invalidPoint;
        const target = token[0..is_index];
        const and_index = std.mem.indexOf(u8, token, " and ") orelse
            return error.invalidPoint;
        const pt_a = token[index + " between ".len .. and_index];
        const pt_b = token[and_index + " and ".len ..];

        return .{ .between = .{
            .target = target,
            .ref_a = std.mem.trim(u8, pt_a, " \n\r\t"),
            .ref_b = std.mem.trim(u8, pt_b, " \n\r\t"),
        } };
    } else {
        return error.invalidPoint;
    }
}

fn addName(
    alloc: std.mem.Allocator,
    names: *std.ArrayList([]const u8),
    indices: *std.StringHashMap(usize),
    name: []const u8,
) !void {
    if (indices.get(name) != null) return;

    const index = names.items.len;
    try names.append(alloc, name);
    try indices.put(name, index);
}

fn uniqueValue(
    matrix: []const f64,
    stride: usize,
    pivot_rows: []const usize,
    column: usize,
    axis: usize,
) !f64 {
    const missing = std.math.maxInt(usize);
    const pivot_row = pivot_rows[column];

    if (pivot_row == missing) return error.Underdetermined;

    for (pivot_rows, 0..) |row, free_col| {
        if (row == missing and
            @abs(matrix[pivot_row * stride + free_col]) > 1e-8)
        {
            return error.Underdetermined;
        }
    }

    return matrix[pivot_row * stride + pivot_rows.len + axis];
}

fn toI64(value: f64) !i64 {
    const rounded = @round(value);
    if (@abs(value - rounded) > 1e-6) return error.NonIntegerCoordinate;
    return @intFromFloat(rounded);
}

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct {
    part1: Coordinates,
    part2: Coordinates,
} {
    var part1: Coordinates = .{
        .x = 0,
        .y = 0,
    };
    var part2: Coordinates = .{
        .x = 0,
        .y = 0,
    };

    // 1. tokenize input to get into lines
    // 2. strip lines so it is (POINT, points operation)
    //      probably strip "is \r\t" then a switch statement
    //          a. contains "at"
    //          b. contains "+ or -"
    //          c. contains "between"
    // 3. append points into a hashmap (key: (x, y)), check list for reference
    // points and do operations
    // **note: it looks like it is out of order for directly going down the list
    // so we might have a queue of operations that is appended after the switch statement
    // can just cycle through it and see if the reference points are in the completed list
    // if they are, then do the operation, if not wait for next cycle

    //    var locations = std.StringHashMap(Coordinates).init(alloc);
    //    defer locations.deinit();

    var operations: std.ArrayList(Operations) = .empty;
    defer operations.deinit(alloc);

    var tokens = std.mem.tokenizeAny(u8, input, "\n");
    while (tokens.next()) |token| {
        const operation = try categorize(token);
        try operations.append(alloc, operation);
    }

    //    for (operations.items) |op| {
    //       switch (op) {
    //           .absolute => |data| {
    //               try locations.put(data.target, data.coordinates);
    //           },
    //           else => {},
    //       }
    //   }

    var derived: std.ArrayList(Operations) = .empty;
    defer derived.deinit(alloc);

    for (operations.items, 0..) |op_a, i| {
        const a = switch (op_a) {
            .relative => |data| data,
            else => continue,
        };

        for (operations.items[i + 1 ..]) |op_b| {
            const b = switch (op_b) {
                .relative => |data| data,
                else => continue,
            };

            if (std.mem.eql(u8, a.target, b.target)) {
                try derived.append(alloc, .{
                    .relative = .{
                        .target = b.ref,
                        .ref = a.ref,
                        .coordinates = .{
                            .x = a.coordinates.x - b.coordinates.x,
                            .y = a.coordinates.y - b.coordinates.y,
                        },
                    },
                });
            }
        }
    }

    for (derived.items) |op| {
        try operations.append(alloc, op);
    }

    var names: std.ArrayList([]const u8) = .empty;
    defer names.deinit(alloc);

    var indices = std.StringHashMap(usize).init(alloc);
    defer indices.deinit();

    for (operations.items) |op| {
        switch (op) {
            .absolute => |d| {
                try addName(alloc, &names, &indices, d.target);
            },
            .relative => |d| {
                try addName(alloc, &names, &indices, d.target);
                try addName(alloc, &names, &indices, d.ref);
            },
            .between => |d| {
                try addName(alloc, &names, &indices, d.target);
                try addName(alloc, &names, &indices, d.ref_a);
                try addName(alloc, &names, &indices, d.ref_b);
            },
        }
    }

    std.debug.print("Unique locations: {d}\n", .{names.items.len});

    //    while (true) {
    //        var progress = false;
    //        for (operations.items) |op| {
    //            switch (op) {
    //                .relative => |data| {
    //                    if (locations.get(data.ref) != null and locations.get(data.target) == null) {
    //                        const pt = locations.get(data.ref).?;
    //                        const x: i64 = data.coordinates.x + pt.x;
    //                        const y: i64 = data.coordinates.y + pt.y;
    //
    //                        try locations.put(data.target, .{ .x = x, .y = y });
    //                        progress = true;
    //                    } else if (locations.get(data.target) != null and locations.get(data.ref) == null) {
    //                        const target = locations.get(data.target).?;
    //                        const x: i64 = target.x - data.coordinates.x;
    //                        const y: i64 = target.y - data.coordinates.y;
    //                        try locations.put(data.ref, .{ .x = x, .y = y });
    //                        progress = true;
    //                    } else continue;
    //                },
    //                .between => |data| {
    //                    if (locations.get(data.ref_a) != null and locations.get(data.ref_b) != null and locations.get(data.target) == null) {
    //                        const a = locations.get(data.ref_a).?;
    //                        const b = locations.get(data.ref_b).?;
    //                        const x = try std.math.divExact(i64, a.x + b.x, 2);
    //                        const y = try std.math.divExact(i64, a.y + b.y, 2);
    //
    //                        try locations.put(data.target, .{ .x = x, .y = y });
    //                        progress = true;
    //                    } else if (locations.get(data.target) != null and
    //                        locations.get(data.ref_a) == null and
    //                        locations.get(data.ref_b) != null)
    //                    {
    //                        const target = locations.get(data.target).?;
    //                        const b = locations.get(data.ref_b).?;
    //                        const x = 2 * target.x - b.x;
    //                        const y = 2 * target.y - b.y;
    //
    //                        try locations.put(data.ref_a, .{ .x = x, .y = y });
    //                        progress = true;
    //                    } else if (locations.get(data.target) != null and
    //                        locations.get(data.ref_a) != null and
    //                        locations.get(data.ref_b) == null)
    //                    {
    //                        const target = locations.get(data.target).?;
    //                        const a = locations.get(data.ref_a).?;
    //                        const x = 2 * target.x - a.x;
    //                        const y = 2 * target.y - a.y;
    //
    //                        try locations.put(data.ref_b, .{ .x = x, .y = y });
    //                        progress = true;
    //                    } else continue;
    //                },
    //                else => {},
    //            }
    //        }
    //        if (!progress) break;
    //    }
    //
    //    if (locations.get("SHOVEL")) |index| {
    //        part1 = .{
    //            .x = @intCast(index.x),
    //            .y = @intCast(index.y),
    //        };
    //    }
    //
    //    std.debug.print("Resolved locations: {d}\n", .{locations.count()});
    //
    //    var unresolved_x = false;
    //    for (operations.items) |op| {
    //        switch (op) {
    //            .relative => |data| {
    //                if (std.mem.eql(u8, data.ref, "X")) {
    //                    unresolved_x = locations.get(data.target) == null;
    //                    std.debug.print("X equation target {s}: {any}\n", .{
    //                        data.target,
    //                        locations.get(data.target),
    //                    });
    //                }
    //            },
    //            else => {},
    //        }
    //    }
    //    std.debug.print("X target resolved: {}\n", .{!unresolved_x});
    //
    //    if (locations.get("X")) |index| {
    //        part2 = .{
    //            .x = @intCast(index.x),
    //            .y = @intCast(index.y),
    //        };
    //    }
    //    inline for (.{ "X", "WTRPVS", "DMQ", "HHCJS", "GS", "GVT", "NP" }) |name| {
    //        std.debug.print("{s}: {any}\n", .{ name, locations.get(name) });
    //    }
    //    std.debug.print("\n--- UNRESOLVED COMPONENT ---\n", .{});
    //
    //    for (operations.items) |op| {
    //        switch (op) {
    //            .absolute => |d| {
    //                if (locations.get(d.target) == null) {
    //                    std.debug.print("{s} at {d},{d}\n", .{
    //                        d.target, d.coordinates.x, d.coordinates.y,
    //                    });
    //                }
    //            },
    //            .relative => |d| {
    //                if (locations.get(d.target) == null or locations.get(d.ref) == null) {
    //                    std.debug.print("{s} = {s} + ({d},{d})\n", .{
    //                        d.target, d.ref, d.coordinates.x, d.coordinates.y,
    //                    });
    //                }
    //            },
    //            .between => |d| {
    //                if (locations.get(d.target) == null or
    //                    locations.get(d.ref_a) == null or
    //                    locations.get(d.ref_b) == null)
    //                {
    //                    std.debug.print("{s} = midpoint({s}, {s})\n", .{
    //                        d.target, d.ref_a, d.ref_b,
    //                    });
    //                }
    //            },
    //        }
    //    }

    const variable_count = names.items.len;
    const stride = variable_count + 2;
    const row_count = operations.items.len;

    // Each row contains:
    // [variable coefficients... | x result | y result]
    const matrix = try alloc.alloc(f64, row_count * stride);
    defer alloc.free(matrix);
    @memset(matrix, 0.0);

    for (operations.items, 0..) |op, r| {
        const base = r * stride;

        switch (op) {
            .absolute => |d| {
                const target = indices.get(d.target) orelse return error.MissingName;
                matrix[base + target] = 1.0;
                matrix[base + variable_count] = @floatFromInt(d.coordinates.x);
                matrix[base + variable_count + 1] = @floatFromInt(d.coordinates.y);
            },
            .relative => |d| {
                const target = indices.get(d.target) orelse return error.MissingName;
                const reference = indices.get(d.ref) orelse return error.MissingName;

                matrix[base + target] += 1.0;
                matrix[base + reference] -= 1.0;
                matrix[base + variable_count] = @floatFromInt(d.coordinates.x);
                matrix[base + variable_count + 1] = @floatFromInt(d.coordinates.y);
            },
            .between => |d| {
                const target = indices.get(d.target) orelse return error.MissingName;
                const a = indices.get(d.ref_a) orelse return error.MissingName;
                const b = indices.get(d.ref_b) orelse return error.MissingName;

                matrix[base + target] += 2.0;
                matrix[base + a] -= 1.0;
                matrix[base + b] -= 1.0;
            },
        }
    }

    // Gaussian elimination with partial pivoting.
    const pivot_rows = try alloc.alloc(usize, variable_count);
    defer alloc.free(pivot_rows);
    @memset(pivot_rows, std.math.maxInt(usize));

    var pivot_row: usize = 0;

    for (0..variable_count) |col| {
        var best_row: ?usize = null;
        var best_value: f64 = 1e-10;

        for (pivot_row..row_count) |r| {
            const value = @abs(matrix[r * stride + col]);
            if (value > best_value) {
                best_value = value;
                best_row = r;
            }
        }

        const selected = best_row orelse continue;

        // Swap the selected row into pivot position.
        for (0..stride) |j| {
            const a = pivot_row * stride + j;
            const b = selected * stride + j;
            const temp = matrix[a];
            matrix[a] = matrix[b];
            matrix[b] = temp;
        }

        // Normalize the pivot row.
        const pivot = matrix[pivot_row * stride + col];
        for (col..stride) |j| {
            matrix[pivot_row * stride + j] /= pivot;
        }

        // Eliminate this column from every other row.
        for (0..row_count) |r| {
            if (r == pivot_row) continue;

            const factor = matrix[r * stride + col];
            if (@abs(factor) <= 1e-10) {
                matrix[r * stride + col] = 0.0;
                continue;
            }

            for (col..stride) |j| {
                matrix[r * stride + j] -=
                    factor * matrix[pivot_row * stride + j];
            }
            matrix[r * stride + col] = 0.0;
        }

        pivot_rows[col] = pivot_row;
        pivot_row += 1;

        if (pivot_row == row_count) break;
    }

    // Get the uniquely determined coordinates.
    const shovel_col = indices.get("SHOVEL") orelse return error.missingshovel;
    const x_col = indices.get("X");

    if (x_col) |col| {
        const answer_x = try uniqueValue(matrix, stride, pivot_rows, col, 0);
        const answer_y = try uniqueValue(matrix, stride, pivot_rows, col, 1);

        part2 = .{
            .x = try toI64(answer_x),
            .y = try toI64(answer_y),
        };
    }

    const shovel_x = try uniqueValue(matrix, stride, pivot_rows, shovel_col, 0);
    const shovel_y = try uniqueValue(matrix, stride, pivot_rows, shovel_col, 1);

    part1 = .{
        .x = try toI64(shovel_x),
        .y = try toI64(shovel_y),
    };

    return .{
        .part1 = part1,
        .part2 = part2,
    };
}
