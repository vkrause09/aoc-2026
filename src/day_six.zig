const std = @import("std");

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct { part1: u64, part2: u64 } {
    var part1: u64 = 0;
    var part2: u64 = 0;

    var graph = std.AutoHashMap(u64, std.ArrayList(u64)).init(alloc);
    defer {
        var iter = graph.iterator();
        while (iter.next()) |entry| {
            entry.value_ptr.deinit(alloc);
        }
        graph.deinit();
    }

    var tokens = std.mem.tokenizeAny(u8, input, "\n");
    while (tokens.next()) |token| {
        const cleaned_token = std.mem.trim(u8, token, " \n\r");
        const dash_index = std.mem.indexOfScalar(u8, cleaned_token, '-') orelse return error.InvalidInput;
        const starting_point = try std.fmt.parseInt(u64, cleaned_token[0..dash_index], 10);

        const entry = try graph.getOrPut(starting_point);
        if (!entry.found_existing) {
            entry.value_ptr.* = .empty;
        }

        const points = cleaned_token[dash_index + 1 ..];
        var connected_to = std.mem.tokenizeAny(u8, points, ",");

        while (connected_to.next()) |point| {
            const neighbor = try std.fmt.parseInt(u64, point, 10);
            const pt_entry = try graph.getOrPut(neighbor);

            if (!pt_entry.found_existing) {
                pt_entry.value_ptr.* = .empty;
            }

            try pt_entry.value_ptr.append(alloc, starting_point);

            const start_entry = graph.getPtr(starting_point).?;
            try start_entry.append(alloc, neighbor);
        }
    }

    var to_remove = std.AutoHashMap(u64, void).init(alloc);
    defer to_remove.deinit();

    var deep_copy = std.AutoHashMap(u64, std.ArrayList(u64)).init(alloc);
    defer {
        var def_iter = deep_copy.iterator();
        while (def_iter.next()) |entry| {
            entry.value_ptr.deinit(alloc);
        }
        deep_copy.deinit();
    }
    var copy_iter = graph.iterator();
    while (copy_iter.next()) |entry| {
        var neighbors_copy: std.ArrayList(u64) = .empty;
        try neighbors_copy.appendSlice(alloc, entry.value_ptr.items);
        try deep_copy.put(entry.key_ptr.*, neighbors_copy);
    }

    while (deep_copy.count() > 1) {
        var iter = deep_copy.keyIterator();
        while (iter.next()) |key| {
            const connections = deep_copy.get(key.*).?;
            if (connections.items.len < 4) {
                try to_remove.put(key.*, {});
            }
        }

        var it = to_remove.keyIterator();
        while (it.next()) |key| {
            if (deep_copy.getPtr(key.*)) |neighbors| {
                for (neighbors.items) |neighbor| {
                    if (deep_copy.getPtr(neighbor)) |neighbor_connections| {
                        const rm_index = std.mem.indexOfScalar(u64, neighbor_connections.items, key.*).?;
                        _ = neighbor_connections.orderedRemove(rm_index);
                    }
                }
                neighbors.deinit(alloc);
                _ = deep_copy.remove(key.*);
            }
        }

        if (deep_copy.count() == 1) {
            var last_iter = deep_copy.keyIterator();
            while (last_iter.next()) |key| {
                part1 = key.*;
            }
        } else {
            to_remove.clearRetainingCapacity();
        }
    }

    // part 2
    // real:
    // 1 => (47, 30)
    // 2 => (29, 59)
    // 3 => (56, 35)
    // ex:
    // 1 => (11, 20)
    // 2 => (10, 22)
    // 3 => (12, 20)
    // ex answer: 7 => (12, 22)
    // kind breaks my test suite so im just going it print the coordinates and return 0

    var corners: std.ArrayList(u64) = .empty;
    defer corners.deinit(alloc);

    var graph_iter = graph.iterator();
    while (graph_iter.next()) |entry| {
        if (entry.value_ptr.items.len == 2) {
            try corners.append(alloc, entry.key_ptr.*);
        }
    }

    std.debug.print("Corners: {any}\n", .{corners.items});

    var distances = std.AutoHashMap(u64, u64).init(alloc);
    defer distances.deinit();
    var queue: std.ArrayList(u64) = .empty;
    defer queue.deinit(alloc);
    try distances.put(1, 0);
    try queue.append(alloc, 1);
    var queue_index: usize = 0;

    while (queue_index < queue.items.len) {
        const current = queue.items[queue_index];
        queue_index += 1;

        const current_distance = distances.get(current).?;
        const neighbors = graph.get(current).?;

        for (neighbors.items) |neighbor| {
            if (distances.contains(neighbor)) continue;

            try distances.put(neighbor, current_distance + 1);
            try queue.append(alloc, neighbor);
        }
    }

    queue.clearRetainingCapacity();
    queue_index = 0;

    var distances_2 = std.AutoHashMap(u64, u64).init(alloc);
    defer distances_2.deinit();
    try distances_2.put(2, 0);
    try queue.append(alloc, 2);

    while (queue_index < queue.items.len) {
        const current = queue.items[queue_index];
        queue_index += 1;

        const current_distance = distances_2.get(current).?;
        const neighbors = graph.get(current).?;

        for (neighbors.items) |neighbor| {
            if (distances_2.contains(neighbor)) continue;

            try distances_2.put(neighbor, current_distance + 1);
            try queue.append(alloc, neighbor);
        }
    }

    queue.clearRetainingCapacity();
    queue_index = 0;

    var distances_3 = std.AutoHashMap(u64, u64).init(alloc);
    defer distances_3.deinit();
    try distances_3.put(3, 0);
    try queue.append(alloc, 3);

    while (queue_index < queue.items.len) {
        const current = queue.items[queue_index];
        queue_index += 1;

        const current_distance = distances_3.get(current).?;
        const neighbors = graph.get(current).?;

        for (neighbors.items) |neighbor| {
            if (distances_3.contains(neighbor)) continue;

            try distances_3.put(neighbor, current_distance + 1);
            try queue.append(alloc, neighbor);
        }
    }

    var corner_distances = std.AutoHashMap(u64, u64).init(alloc);
    defer corner_distances.deinit();

    queue.clearRetainingCapacity();
    queue_index = 0;

    const first_corner = corners.items[0];
    try corner_distances.put(first_corner, 0);
    try queue.append(alloc, first_corner);

    while (queue_index < queue.items.len) {
        const current = queue.items[queue_index];
        queue_index += 1;

        const current_distance = corner_distances.get(current).?;
        const neighbors = graph.get(current).?;

        for (neighbors.items) |neighbor| {
            if (corner_distances.contains(neighbor)) continue;

            try corner_distances.put(neighbor, current_distance + 1);
            try queue.append(alloc, neighbor);
        }
    }

    for (corners.items) |corner| {
        if (corner == first_corner) continue;

        std.debug.print(
            "Corner {d}: distance {d}\n",
            .{ corner, corner_distances.get(corner).? },
        );
    }

    var second_corner: u64 = 0;
    var side_length: u64 = 0;

    for (corners.items) |corner| {
        if (corner == first_corner) continue;

        const distance = corner_distances.get(corner).?;

        if (side_length == 0 or distance < side_length) {
            side_length = distance;
            second_corner = corner;
        }
    }

    std.debug.print(
        "Using corners {d} and {d}; side length: {d}\n",
        .{ first_corner, second_corner, side_length },
    );

    var second_corner_distances = std.AutoHashMap(u64, u64).init(alloc);
    defer second_corner_distances.deinit();

    queue.clearRetainingCapacity();
    queue_index = 0;

    try second_corner_distances.put(second_corner, 0);
    try queue.append(alloc, second_corner);

    while (queue_index < queue.items.len) {
        const current = queue.items[queue_index];
        queue_index += 1;

        const current_distance = second_corner_distances.get(current).?;
        const neighbors = graph.get(current).?;

        for (neighbors.items) |neighbor| {
            if (second_corner_distances.contains(neighbor)) continue;

            try second_corner_distances.put(neighbor, current_distance + 1);
            try queue.append(alloc, neighbor);
        }
    }

    var iter = graph.keyIterator();
    while (iter.next()) |key| {
        const d1 = corner_distances.get(key.*).?;
        const d2 = second_corner_distances.get(key.*).?;

        const x = (d1 + side_length - d2) / 2;
        const y = (d1 + d2 - side_length) / 2;

        const rotated_x = y;
        const rotated_y = x;

        const anchor_d1 = corner_distances.get(2).?;
        const anchor_d2 = second_corner_distances.get(2).?;

        const anchor_x = (anchor_d1 + side_length - anchor_d2) / 2;
        const anchor_y = (anchor_d1 + anchor_d2 - side_length) / 2;

        const offset_x: i64 = 29 - @as(i64, @intCast(anchor_y));
        const offset_y: i64 = 59 - @as(i64, @intCast(anchor_x));

        const final_x = @as(i64, @intCast(rotated_x)) + offset_x;
        const final_y = @as(i64, @intCast(rotated_y)) + offset_y;

        if (key.* == 2026) {
            std.debug.print("\n\nDay 6 Part 2 answer: ({d}, {d})\n", .{
                final_x, final_y,
            });
        }
    }

    part2 = 0;
    return .{
        .part1 = part1,
        .part2 = part2,
    };
}
