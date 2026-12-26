pub fn build(b: *std.Build) void {
    const chips: []const []const u8 = &.{
        "stm32g030c",
        "stm32g030f",
        "stm32g030j",
        "stm32g030k",
    };

    const microbe_rt_dep = b.dependency("microbe-rt", .{});
    const microbe_rt_module = microbe_rt_dep.module("microbe");
    const chip_util_module = microbe_rt_dep.module("chip_util");
    for (chips) |name| {
        const module = b.addModule(name, .{
            .source_file = .{
                .path = b.allocator.print("src/{s}.zig", .{name}) catch unreachable,
            },
            .dependencies = &.{
                .{ .name = "microbe", .module = microbe_rt_module },
                .{ .name = "chip_util", .module = chip_util_module },
            },
        });
        module.dependencies.put("chip", module) catch unreachable;
    }
}

pub const stm32g030j6 = Chip{
    .name = "STM32G030J6",
    .dependency_name = "microbe-stm32",
    .module_name = "stm32g030j",
    .core = Core.cortex_m0plus,
    .memory_regions = &.{
        main_flash(0x08000000, 32 * 1024),
        main_ram(0x20000000, 8 * 1024),
    },
};

pub const stm32g030f6 = Chip{
    .name = "STM32G030F6",
    .dependency_name = "microbe-stm32",
    .module_name = "stm32g030f",
    .core = Core.cortex_m0plus,
    .memory_regions = &.{
        main_flash(0x08000000, 32 * 1024),
        main_ram(0x20000000, 8 * 1024),
    },
};

pub const stm32g030k6 = Chip{
    .name = "STM32G030K6",
    .dependency_name = "microbe-stm32",
    .module_name = "stm32g030k",
    .core = Core.cortex_m0plus,
    .memory_regions = &.{
        main_flash(0x08000000, 32 * 1024),
        main_ram(0x20000000, 8 * 1024),
    },
};

pub const stm32g030k8 = Chip{
    .name = "STM32G030K8",
    .dependency_name = "microbe-stm32",
    .module_name = "stm32g030k",
    .core = Core.cortex_m0plus,
    .memory_regions = &.{
        main_flash(0x08000000, 64 * 1024),
        main_ram(0x20000000, 8 * 1024),
    },
};

pub const stm32g030c6 = Chip{
    .name = "STM32G030C6",
    .dependency_name = "microbe-stm32",
    .module_name = "stm32g030c",
    .core = Core.cortex_m0plus,
    .memory_regions = &.{
        main_flash(0x08000000, 32 * 1024),
        main_ram(0x20000000, 8 * 1024),
    },
};

pub const stm32g030c8 = Chip{
    .name = "STM32G030C8",
    .dependency_name = "microbe-stm32",
    .module_name = "stm32g030c",
    .core = Core.cortex_m0plus,
    .memory_regions = &.{
        main_flash(0x08000000, 64 * 1024),
        main_ram(0x20000000, 8 * 1024),
    },
};

const main_flash = microbe.Memory_Region.main_flash;
const main_ram = microbe.Memory_Region.main_ram;
const Core = microbe.Core;
const Chip = microbe.Chip;
const microbe = @import("microbe");
const std = @import("std");
