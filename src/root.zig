pub const User = @import("user.zig");
pub const Context = @import("context.zig");

const std = @import("std");

test "alloc" {
    var gpa = std.heap.GeneralPurposeAllocator(.{
        .thread_safe = true,
    }){};
    defer {
        _ = gpa.deinit();
        std.debug.print("shutting down...\n", .{});
    }

    const username = try std.fmt.allocPrint(
        gpa.allocator(),
        "user-{d}",
        .{1},
    );

    std.debug.print("{s}\n", .{username});
}
