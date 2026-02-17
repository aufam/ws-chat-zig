const std = @import("std");
const zap = @import("zap");

const Self = @This();
pub const Handle = zap.WebSockets.Handler(Self);

username: []const u8,
chatroom: []const u8,
_sargs: Handle.SubscribeArgs,
_settings: Handle.WebSocketSettings,

pub fn onOpen(self: ?*Self, handle: zap.WebSockets.WsHandle) !void {
    if (self == null) return;
    _ = try Handle.subscribe(handle, &self.?._sargs);

    // TODO: dynamic?
    var buf: [128]u8 = undefined;
    const message = try std.fmt.bufPrint(&buf, "{s} joined the chat.", .{self.?.username});

    Handle.publish(.{ .channel = self.?.chatroom, .message = message });
    std.log.info("new websocket opened: {s}", .{message});
}

pub fn onClose(self: ?*Self, uuid: isize) !void {
    _ = uuid;
    if (self == null) return;

    // TODO: dynamic?
    var buf: [128]u8 = undefined;
    const message = try std.fmt.bufPrint(&buf, "{s} left the chat.", .{self.?.username});

    Handle.publish(.{ .channel = self.?.chatroom, .message = message });
    std.log.info("websocket closed: {s}", .{message});
}

pub fn onMessage(self: ?*Self, handle: zap.WebSockets.WsHandle, message: []const u8, is_text: bool) !void {
    _ = handle;
    _ = is_text;
    if (self == null) return;

    Handle.publish(.{ .channel = self.?.chatroom, .message = message });
    std.log.info("{s}", .{message});
}
