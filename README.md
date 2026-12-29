# Single-cycle RISC-V processor in Verilog

This educational 32-bit processor implements a subset of RV32I. Each clock cycle fetches one instruction, decodes it, performs an ALU operation and, when enabled, writes the result back to the register file. The four LED outputs show the low four bits of the ALU result.

## Sample program

The register file initializes x5 to 5 and x6 to 4. The default program in `memfile.mem` uses those values to demonstrate two register writes.

| PC | Machine code | Instruction | Expected write |
|---|---|---|---|
| 0x00 | 0062F433 | AND x8, x5, x6 | x8 = 4 |
| 0x04 | 0062EBB3 | OR x23, x5, x6 | x23 = 5 |

## Simulation

Run these commands from the repository root with Icarus Verilog installed.

```sh
iverilog -g2012 -I rtl -s topTB -o sim.vvp rtl/TopMod.v tb/topTB.v
vvp sim.vvp
```

TopMod includes its dependencies, so compiling every RTL file separately can cause duplicate module definitions. Keep the working directory at the repository root so the simulator can find the memory file. The original testbench supplies a clock and active-low reset, then exits without printing or checking results.

For Vivado simulation, use `rtl/TopMod.v` as the design entry point, add `rtl` to the include path, add `memfile.mem` as a memory initialization file and select `tb/topTB.v` as the simulation source. Inspect `Top.PC_Top`, `Top.RD_Instr`, `Top.Result` and `Top.Register_File.Register` in the waveform viewer.

## Scope and limitations

- The ALU implements addition, subtraction, AND, OR and a sign-based less-than comparison. Signed overflow can affect the comparison.
- The load and store paths index data memory directly with the ALU result. Register x0 is writable.
- The decoder recognizes branches, but the program counter always advances by four.
- Reset release coincides with a rising clock edge in the original testbench. The first active cycle can vary by simulator.
- Only two instruction words are initialized. Later cycles can show unknown values. The alternate files in `examples/` are archived inputs and are not loaded by default.
