//! The host environment the session runs the compiler against: its `Io`, its cache and lib
//! directories, its analysis thread pool, and the `repl` module a line's source imports.
//!
//! `std.Io.Threaded` serves every target. On WASI it runs single threaded over the preview1
//! syscalls; there the session uses one thread, and its directories come from the preopens the
//! host supplies. Each operation switches on the operating system inline, as the compiler's `main`
//! does, so the session sees one interface.

const std = @import("std");
const builtin = @import("builtin");
const compiler = @import("compiler");
const Io = std.Io;

const native_os = builtin.target.os.tag;

/// Whether the compiler's per-thread id table exists. The table is process-global: one serves the
/// eval session and every codegen compile in the process, so it is allocated once, from the
/// process-lifetime allocator, and lives as long as the process does.
var id_table_allocated: bool = false;

/// The process-lifetime allocator for the target, chosen as the compiler's own `main` chooses its
/// root allocator (see `main.main`).
const process_allocator = if (native_os == .wasi)
    std.heap.wasm_allocator
else if (builtin.link_libc)
    std.heap.c_allocator
else
    std.heap.smp_allocator;

pub const Environment = struct {
    gpa: std.mem.Allocator,
    io_impl: std.Io.Threaded,

    /// The name a line's source imports the prelude by (see `prelude.zig`), and the directory its
    /// root file is written to in a compilation's source directory.
    pub const repl_module_name = "repl";
    const repl_module_root = "prelude.zig";

    pub fn init(gpa: std.mem.Allocator) Environment {
        return .{ .gpa = gpa, .io_impl = .init(gpa, .{}) };
    }

    pub fn deinit(self: *Environment) void {
        self.io_impl.deinit();
    }

    pub fn io(self: *Environment) Io {
        return self.io_impl.io();
    }

    /// Closes the directories `directories` opened. On WASI they are the host's preopens, which
    /// every session and compile in the process shares, so they stay open.
    pub fn closeDirectories(self: *Environment, dirs: *std.zig.Directories) void {
        switch (native_os) {
            .wasi => {},
            else => dirs.deinit(self.io()),
        }
    }

    /// The threads a compilation runs on, as the command line counts them when `-j` isn't given
    /// (see `main.buildOutputType`): one per CPU, and at most as many as there are thread ids for.
    pub fn threadLimit() usize {
        return @min(
            @max(std.Thread.getCpuCount() catch 1, 1),
            std.math.maxInt(compiler.Zcu.PerThread.IdBacking),
        );
    }

    /// Prepares the compiler's analysis and codegen concurrency as the command line does (see
    /// `main.setThreadLimit`): bounds this environment's threads to `thread_limit` in total, and
    /// brings up the process-global thread-id table the first time.
    pub fn prepareThreads(self: *Environment, thread_limit: usize) !void {
        std.debug.assert(thread_limit >= 1);
        // ? The calling thread is one of them, and analysis and the linker run concurrently, so
        // both limits take the rest.
        const limit: Io.Limit = .limited(thread_limit - 1);
        self.io_impl.setAsyncLimit(limit);
        self.io_impl.concurrent_limit = limit;
        if (id_table_allocated) return;
        try compiler.Zcu.PerThread.Id.allocate(process_allocator, @max(thread_limit, 2));
        id_table_allocated = true;
    }

    /// The environment variables a compilation sees, an empty map.
    pub fn environMap(arena: std.mem.Allocator) !*std.process.Environ.Map {
        const environ_map = try arena.create(std.process.Environ.Map);
        environ_map.* = try std.process.Environ.empty.createMap(arena);
        return environ_map;
    }

    /// Resolves `target_query` as the command line does (see `main.createModule`).
    pub fn resolveTarget(
        self: *Environment,
        arena: std.mem.Allocator,
        target_query: std.Target.Query,
    ) compiler.Module.ResolvedTarget {
        return .{
            .result = std.zig.resolveTargetQueryOrFatal(self.io(), arena, target_query),
            .is_native_os = target_query.isNativeOs(),
            .is_native_abi = target_query.isNativeAbi(),
            .is_explicit_dynamic_linker = target_query.dynamic_linker != null,
        };
    }

    /// Writes the prelude to a directory named `repl_module_name` in `source_dir`, a directory
    /// relative to the global cache directory, and adds it to `root_mod`'s dependencies under that
    /// name. The module inherits the root module's options, as `main.createModule` creates a
    /// dependency.
    pub fn addReplModule(
        self: *Environment,
        arena: std.mem.Allocator,
        dirs: std.zig.Directories,
        source_dir: []const u8,
        root_mod: *compiler.Module,
        config: compiler.Compilation.Config,
    ) !void {
        const cache = dirs.global_cache.handle;
        const module_dir = try std.fs.path.join(arena, &.{ source_dir, repl_module_name });
        try cache.createDirPath(self.io(), module_dir);
        const module_path = try std.fs.path.join(arena, &.{ module_dir, repl_module_root });
        var file = try cache.createFile(self.io(), module_path, .{ .truncate = true });
        defer file.close(self.io());
        var buffer: [256]u8 = undefined;
        var writer = file.writer(self.io(), &buffer);
        try writer.interface.writeAll(@embedFile("prelude.zig"));
        try writer.interface.flush();

        const repl_mod = try compiler.Module.create(arena, .{
            .paths = .{
                .root = .{ .root = .global_cache, .sub_path = module_dir },
                .root_src_path = repl_module_root,
            },
            .fully_qualified_name = repl_module_name,
            .cc_argv = &.{},
            .inherited = .{},
            .global = config,
            .parent = root_mod,
        });
        try root_mod.deps.put(arena, repl_module_name, repl_mod);
    }

    pub fn directories(
        self: *Environment,
        arena: std.mem.Allocator,
        zig_lib: []const u8,
        cache_dir: []const u8,
        environ_map: *std.process.Environ.Map,
    ) !std.zig.Directories {
        const cwd = try std.zig.getResolvedCwd(self.io(), arena);
        // ? WASI reaches the filesystem through the host's preopens, so the lib and cache are the
        // preopens `std.zig.Directories.init` looks up by name (`/lib`, `/cache`); any other OS
        // opens the paths it is given.
        return .init(arena, self.io(), .{
            .override_zig_lib = switch (native_os) {
                .wasi => null,
                else => zig_lib,
            },
            .override_global_cache = switch (native_os) {
                .wasi => null,
                else => cache_dir,
            },
            .build_root = null,
            .local_cache_strat = .global,
            .preopens = switch (native_os) {
                .wasi => try .init(arena),
                else => .empty,
            },
            .self_exe_path = switch (native_os) {
                .wasi => {},
                else => ".",
            },
            .environ_map = environ_map,
            .cwd = cwd,
        });
    }
};
