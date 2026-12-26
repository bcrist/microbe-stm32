const std = @import("std");
const chip = @import("chip");

pub const Pad_ID = chip.Pad_ID;
pub const IOPort = chip.registers.types.gpio.IOPort;
pub const IOMode = chip.registers.types.gpio.IOMode;
pub const Slew_Rate = chip.registers.types.gpio.Slew_Rate;
pub const DriveMode = chip.registers.types.gpio.DriveMode;
pub const TerminationMode = chip.registers.types.gpio.TerminationMode;

pub const Port_Data_Type = u16;

pub fn get_offset(comptime pad: Pad_ID) comptime_int {
    return comptime std.fmt.parseInt(u4, @tagName(pad)[2..], 10) catch unreachable;
}

pub fn getIOPort(comptime pad: Pad_ID) IOPort {
    return comptime @field(IOPort, @tagName(pad)[1..2]);
}

pub fn getIOPorts(comptime pads: []const Pad_ID) []const IOPort {
    comptime {
        var ports: []const IOPort = &[_]IOPort{};
        outer: inline for (pads) |pad| {
            const port = getIOPort(pad);
            inline for (ports) |p| {
                if (p == port) continue :outer;
            }
            ports = ports ++ &[_]IOPort{port};
        }
        return ports;
    }
}

pub fn get_pads_in_port(
    comptime pads: []const Pad_ID,
    comptime port: IOPort,
    comptime min_offset: comptime_int,
    comptime max_offset: comptime_int,
) []const Pad_ID {
    comptime {
        var pads_in_port: []const Pad_ID = &.{};
        inline for (pads) |pad| {
            const pad_port = getIOPort(pad);
            const pad_offset = get_offset(pad);
            if (pad_port == port and pad_offset >= min_offset and pad_offset <= max_offset) {
                pads_in_port = pads_in_port ++ &[_]Pad_ID{pad};
            }
        }
        return pads_in_port;
    }
}

pub fn ensurePortsEnabled(comptime pads: []const Pad_ID) void {
    var v = chip.registers.RCC.IOPENR.read();
    inline for (comptime getIOPorts(pads)) |port| {
        @field(v, "GPIO" ++ @tagName(port) ++ "EN") = .clock_enabled;
    }
    chip.registers.RCC.IOPENR.write(v);
}

pub fn configureSlew_Rate(comptime pads: []const Pad_ID, comptime slew: Slew_Rate) void {
    inline for (comptime getIOPorts(pads)) |port| {
        const port_regs = @field(chip.registers, "GPIO" ++ @tagName(port));
        var v = port_regs.OSPEEDR.read();
        inline for (comptime get_pads_in_port(pads, port, 0, 15)) |pad| {
            @field(v, "OSPEEDR" ++ @tagName(pad)[2..]) = slew;
        }
        port_regs.OSPEEDR.write(v);
    }
}

pub fn configureDriveMode(comptime pads: []const Pad_ID, comptime mode: DriveMode) void {
    inline for (comptime getIOPorts(pads)) |port| {
        const port_regs = @field(chip.registers, "GPIO" ++ @tagName(port));
        var v = port_regs.OTYPER.read();
        inline for (comptime get_pads_in_port(pads, port, 0, 15)) |pad| {
            @field(v, "OT" ++ @tagName(pad)[2..]) = mode;
        }
        port_regs.OTYPER.write(v);
    }
}

pub fn configureTermination(comptime pads: []const Pad_ID, comptime mode: TerminationMode) void {
    inline for (comptime getIOPorts(pads)) |port| {
        const port_regs = @field(chip.registers, "GPIO" ++ @tagName(port));
        var v = port_regs.PUPDR.read();
        inline for (comptime get_pads_in_port(pads, port, 0, 15)) |pad| {
            @field(v, "PUPD" ++ @tagName(pad)[2..]) = mode;
        }
        port_regs.PUPDR.write(v);
    }
}

pub fn configureMODER(comptime pads: []const Pad_ID, comptime mode: IOMode) void {
    inline for (comptime getIOPorts(pads)) |port| {
        const port_regs = @field(chip.registers, "GPIO" ++ @tagName(port));
        var v = port_regs.MODER.read();
        inline for (comptime get_pads_in_port(pads, port, 0, 15)) |pad| {
            @field(v, "MODER" ++ @tagName(pad)[2..]) = mode;
        }
        port_regs.MODER.write(v);
    }
}

pub fn configureAsInput(comptime pads: []const Pad_ID) void {
    configureMODER(pads, .input);
}
pub fn configureAsOutput(comptime pads: []const Pad_ID) void {
    configureMODER(pads, .output);
}
pub fn configureAsUnused(comptime pads: []const Pad_ID) void {
    configureMODER(pads, .analog);
}
pub fn configureAsAlternateFunction(comptime pads: []const Pad_ID, comptime afs: []const []const u8) void {
    inline for (comptime getIOPorts(pads)) |port| {
        const port_regs = @field(chip.registers, "GPIO" ++ @tagName(port));
        const afrl_pads = comptime get_pads_in_port(pads, port, 0, 7);
        const afrh_pads = comptime get_pads_in_port(pads, port, 8, 15);

        if (afrl_pads.len > 0) {
            var v = port_regs.AFRL.read();
            inline for (pads, 0..) |pad, i| {
                const pad_port = comptime getIOPort(pad);
                const pad_offset = comptime get_offset(pad);
                if (pad_port == port and pad_offset >= 0 and pad_offset <= 7) {
                    const AFType = @field(chip.registers.types.gpio, @tagName(pad) ++ "_AF");
                    @field(v, "AFSEL" ++ @tagName(pad)[2..]) = std.enums.nameCast(AFType, afs[i]);
                }
            }
            port_regs.AFRL.write(v);
        }
        if (afrh_pads.len > 0) {
            var v = port_regs.AFRH.read();
            inline for (pads, 0..) |pad, i| {
                const pad_port = comptime getIOPort(pad);
                const pad_offset = comptime get_offset(pad);
                if (pad_port == port and pad_offset >= 8 and pad_offset <= 15) {
                    const AFType = @field(chip.registers.types.gpio, @tagName(pad) ++ "_AF");
                    @field(v, "AFSEL" ++ @tagName(pad)[2..]) = std.enums.nameCast(AFType, afs[i]);
                }
            }
            port_regs.AFRH.write(v);
        }
    }
    configureMODER(pads, .alternate_function);
}

pub fn isOutput(comptime pad: Pad_ID) bool {
    const port = comptime getIOPort(pad);
    var v = @field(chip.registers, "GPIO" ++ @tagName(port)).MODER.read();
    return @field(v, "MODER" ++ @tagName(pad)[2..]) == .output;
}

pub fn read_input_port(comptime port: IOPort) u16 {
    return @as(u16, @truncate(@field(chip.registers, "GPIO" ++ @tagName(port)).IDR.raw));
}

pub fn read_output_port(comptime port: IOPort) u16 {
    return @as(u16, @truncate(@field(chip.registers, "GPIO" ++ @tagName(port)).ODR.raw));
}

pub fn write_output_port(comptime port: IOPort, state: u16) void {
    const state32: u32 = state;
    @field(chip.registers, "GPIO" ++ @tagName(port)).ODR.raw = state32;
}

pub fn modify_output_port(comptime port: IOPort, bits_to_clear: u16, bits_to_set: u16) void {
    const bsr = @as(u32, bits_to_set) | @shlExact(@as(u32, bits_to_clear), 16);
    @field(chip.registers, "GPIO" ++ @tagName(port)).BSRR.raw = bsr;
}

pub fn read_input(comptime pad: Pad_ID) u1 {
    const port = comptime getIOPort(pad);
    var v = @field(chip.registers, "GPIO" ++ @tagName(port)).IDR.read();
    return @field(v, "D" ++ @tagName(pad)[2..]);
}

pub fn read_output(comptime pad: Pad_ID) u1 {
    const port = comptime getIOPort(pad);
    var v = @field(chip.registers, "GPIO" ++ @tagName(port)).ODR.read();
    return @field(v, "D" ++ @tagName(pad)[2..]);
}

pub fn write_output(comptime pad: Pad_ID, state: u1) void {
    const port = comptime getIOPort(pad);
    if (state == 0) {
        const BRR = chip.registers.types.gpio.BRR;
        var v = BRR{};
        @field(v, "BR" ++ @tagName(pad)[2..]) = .reset;
        @field(chip.registers, "GPIO" ++ @tagName(port)).BRR.write(v);
    } else {
        const BSRR = chip.registers.types.gpio.BSRR;
        var v = BSRR{};
        @field(v, "BS" ++ @tagName(pad)[2..]) = .set;
        @field(chip.registers, "GPIO" ++ @tagName(port)).BSRR.write(v);
    }
}
