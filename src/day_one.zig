const std = @import("std");

const Dict = struct {
    id: u64,
    count: usize,
};

fn lessThan(_: void, a: Dict, b: Dict) bool {
    return a.count > b.count;
}

pub fn solve(alloc: std.mem.Allocator, data: []const u8) !struct { part1: u64, part2: u64 } {
    var counts = std.AutoHashMap(u64, usize).init(alloc);
    defer counts.deinit();

    var tokens = std.mem.tokenizeAny(u8, data, " \t\r\n");
    while (tokens.next()) |token| {
        const id = try std.fmt.parseInt(u64, token, 10);
        const entry = try counts.getOrPut(id);
        if (!entry.found_existing) {
            entry.value_ptr.* = 0;
        }
        entry.value_ptr.* += 1;
    }

    var list = try std.ArrayList(Dict).initCapacity(alloc, counts.count());
    defer list.deinit(alloc);

    var it = counts.iterator();
    while (it.next()) |kv| {
        list.appendAssumeCapacity(.{ .id = kv.key_ptr.*, .count = kv.value_ptr.* });
    }

    std.mem.sort(Dict, list.items, {}, lessThan);

    const len = list.items.len;
    const part1 = list.items[0].id * list.items[1].id * list.items[2].id;
    const part2 = list.items[len - 1].id * list.items[len - 2].id * list.items[len - 3].id;

    return .{ .part1 = part1, .part2 = part2 };
}
