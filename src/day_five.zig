const std = @import("std");

const Button = union(enum) {
    append: u64,
    multiply: u64,
    divide: u64,
    replace: struct { from: u64, to: u64 },
    oct: void,
    bksp: void,
};

fn parseButton(token: []const u8) !Button {
    if (token.len == 0) return error.InvalidButton;

    if (token[0] == '*') {
        return Button{ .multiply = try std.fmt.parseInt(u64, token[1..], 10) };
    } else if (token[0] == '/') {
        return Button{ .divide = try std.fmt.parseInt(u64, token[1..], 10) };
    } else if (token.len == 1 and std.ascii.isDigit(token[0])) {
        return Button{ .append = token[0] - '0' };
    } else if (std.mem.indexOf(u8, token, "->")) |index| {
        return Button{ .replace = .{
            .from = try std.fmt.parseInt(u64, token[0..index], 10),
            .to = try std.fmt.parseInt(u64, token[index + 2 ..], 10),
        } };
    } else if (std.mem.eql(u8, "oct", token)) {
        return Button{ .oct = {} };
    } else if (std.mem.eql(u8, "bksp", token)) {
        return Button{ .bksp = {} };
    } else {
        return error.InvalidButton;
    }
}

fn doButton(value: u64, button: Button) !u64 {
    switch (button) {
        .append => |num| {
            var multiplier: u64 = 10;
            var remaining = num;
            while (remaining >= 10) : (remaining /= 10) {
                multiplier *= 10;
            }
            const shifted = try std.math.mul(u64, value, multiplier);
            return try std.math.add(u64, shifted, num);
        },
        .multiply => |num| return try std.math.mul(u64, value, num),
        .divide => |num| {
            if (num == 0) return error.DivisionByZero;
            return value / num;
        },
        .replace => |num| {
            if (value == 0) {
                return if (num.from == 0) num.to else 0;
            }

            var n = value;
            var result: u64 = 0;
            var multiplier: u64 = 1;

            while (n > 0) {
                const digit = n % 10;
                const new_digit = if (digit == num.from) num.to else digit;

                result += new_digit * multiplier;
                multiplier *= 10;
                n /= 10;
            }

            return result;
        },
        .oct => {
            var n = value;
            var result: u64 = 0;
            var multiplier: u64 = 1;

            while (n > 0) {
                const digit = n % 8;
                result += digit * multiplier;
                multiplier *= 10;
                n /= 8;
            }
            return result;
        },
        .bksp => return value / 10,
    }
}

pub fn solve(alloc: std.mem.Allocator, input: []const u8) !struct { part1: u64, part2: u64 } {
    var part1: u64 = 0;
    var part2: u64 = 0;

    // [A] appends
    // [*A] multiplies
    // [/A] divides
    // [A -> B] replaces all A's with B's
    // [oct] replaces with octal representation
    // [bksp] removes rightmost digit
    //
    // goal -> find all numbers that can be represented in at most 3 moves,
    // then **sum** them together
    // (everythig starts at 0)

    var seen = std.AutoHashMap(u64, void).init(alloc);
    defer seen.deinit();
    var frontier = std.AutoHashMap(u64, void).init(alloc);
    defer frontier.deinit();
    var next_frontier = std.AutoHashMap(u64, void).init(alloc);
    defer next_frontier.deinit();

    try seen.put(0, {});
    try frontier.put(0, {});

    var buttons: std.ArrayList(Button) = .empty;
    defer buttons.deinit(alloc);

    var tokens = std.mem.tokenizeAny(u8, input, "[");
    while (tokens.next()) |token| {
        const cleaned_token = std.mem.trim(u8, token, "]\r\n ");
        const button = try parseButton(cleaned_token);
        try buttons.append(alloc, button);
    }

    for (0..3) |_| {
        var iter = frontier.keyIterator();
        while (iter.next()) |key| {
            for (buttons.items) |button| {
                const result = try doButton(key.*, button);

                if (!seen.contains(result)) {
                    try seen.put(result, {});
                    try next_frontier.put(result, {});
                }
            }
        }
        std.mem.swap(
            std.AutoHashMap(u64, void),
            &frontier,
            &next_frontier,
        );
        next_frontier.clearRetainingCapacity();
    }

    var i = seen.keyIterator();
    while (i.next()) |key| {
        part1 = try std.math.add(u64, part1, key.*);
    }

    seen.clearRetainingCapacity();
    frontier.clearRetainingCapacity();
    next_frontier.clearRetainingCapacity();

    try seen.put(0, {});
    try frontier.put(0, {});

    // for (0..9999) |_| {
    while (frontier.count() > 0) {
        var iter = frontier.keyIterator();
        while (iter.next()) |key| {
            for (buttons.items) |button| {
                const result = try doButton(key.*, button);

                if (result <= 9999 and !seen.contains(result)) {
                    try seen.put(result, {});
                    try next_frontier.put(result, {});
                }
            }
        }
        std.mem.swap(
            std.AutoHashMap(u64, void),
            &frontier,
            &next_frontier,
        );
        next_frontier.clearRetainingCapacity();
    }

    i = seen.keyIterator();
    while (i.next()) |key| {
        part2 = try std.math.add(u64, part2, key.*);
    }

    return .{ .part1 = part1, .part2 = part2 };
}
