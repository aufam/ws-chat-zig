const std = @import("std");
const zap = @import("zap");

const Self = @This();
const User = @import("user.zig");

allocator: std.mem.Allocator,
channel: []const u8,
lock: std.Thread.Mutex = .{},
users: std.ArrayList(*User) = .empty,

pub fn deinit(self: *Self) void {
    for (self.users.items) |user| {
        self.allocator.free(user.username);
        self.allocator.destroy(user);
    }
    self.users.deinit(self.allocator);
}

pub fn newUser(self: *Self) std.mem.Allocator.Error!*User {
    self.lock.lock();
    defer self.lock.unlock();

    // TODO: username by Request?
    const username = try std.fmt.allocPrint(
        self.allocator,
        "user-{d}",
        .{self.users.items.len},
    );

    const user = try self.allocator.create(User);
    user.* = .{
        .username = username,
        .chatroom = self.channel,
        // used in subscribe()
        ._sargs = .{
            .context = user,
            .channel = self.channel,
            .force_text = true,
        },
        // used in upgrade()
        ._settings = .{
            .context = user,
            .on_open = User.onOpen,
            .on_close = User.onClose,
            .on_message = User.onMessage,
        },
    };
    try self.users.append(self.allocator, user);

    return user;
}

pub fn onUpgrade(self: *Self, r: zap.Request, target_protocol: []const u8) !void {
    // make sure we're talking the right protocol
    if (!std.mem.eql(u8, target_protocol, "websocket")) {
        std.log.warn("received illegal protocol: {s}", .{target_protocol});
        r.setStatus(.bad_request);
        r.sendBody("400 - BAD REQUEST") catch unreachable;
        return;
    }
    var user = self.newUser() catch |err| {
        std.log.err("Error creating context: {any}", .{err});
        return;
    };

    try User.Handle.upgrade(r.h, &user._settings);
    std.log.info("connection upgrade OK", .{});
}
