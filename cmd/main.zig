const std = @import("std");
const zap = @import("zap");

const Context = @import("ws-chat").Context;
var ctx: Context = undefined;

fn onRequest(r: zap.Request) !void {
    r.setStatus(.not_found);
}

fn onUpgrade(r: zap.Request, target_protocol: []const u8) !void {
    try ctx.onUpgrade(r, target_protocol);
}

pub fn main() !void {
    var gpa = std.heap.GeneralPurposeAllocator(.{ .thread_safe = true }){};
    defer _ = gpa.deinit();

    ctx = .{
        .channel = "chatroom",
        .allocator = gpa.allocator(),
    };
    defer ctx.deinit();

    var listener = zap.HttpListener.init(.{
        .port = 3000,
        .on_request = onRequest,
        .on_upgrade = onUpgrade,
        .max_clients = 1000,
        .max_body_size = 1 * 1024,
        .public_folder = "static",
        .log = true,
    });
    try listener.listen();

    zap.start(.{
        .threads = 1,
        .workers = 1,
    });
}
