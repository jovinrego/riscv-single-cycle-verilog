# Single-cycle RISC-V processor in Verilog

This educational 32-bit processor implements a subset of RV32I. Each clock cycle fetches one instruction, decodes it, performs an ALU operation and, when enabled, writes the result back to the register file. The four LED outputs show the low four bits of the ALU result.

## Sample program

The register file initializes x5 to 5 and x6 to 4. The default program in `memfile.mem` uses those values to demonstrate two register writes.

| PC | Machine code | Instruction | Expected write |
|---|---|---|---|
| 0x00 | 0062F433 | AND x8, x5, x6 | x8 = 4 |
| 0x04 | 0062EBB3 | OR x23, x5, x6 | x23 = 5 |

## Module hierarchy

Each line gives the instance name followed by its module type. Use `TopMod` for synthesis and `topTB` for simulation.

```text
topTB
└── Top (TopMod)
    ├── PC (PCMod)
    ├── PC_Adder (Adder)
    ├── Instruction_Memory (InstrMem)
    ├── Register_File (RegFile)
    ├── Sign_Extend (Extend)
    ├── Mux_Register_to_ALU (mux)
    ├── ALU (ALU)
    ├── Control_Unit_Top (controlUnit)
    │   ├── Main_Decoder (MainDec)
    │   └── ALU_Decoder (AluDec)
    ├── Data_Memory (DataMem)
    └── Mux_DataMemory_to_Register (mux)
```

## Testbenches

- [Original testbench](tb/original/topTB.v) drives the clock and active-low reset for waveform inspection. Reset is released on a rising edge, so the first active cycle can vary by simulator.
- [Self-checking testbench](tb/topTB.v) releases reset on a falling edge and verifies the two register writes.

Both files define `topTB`. Compile only one at a time. To run the original, replace `tb/topTB.v` with `tb/original/topTB.v` in the commands below or select only the original file as the Vivado simulation source.

## Simulation

From the repository root, run the following commands in a Vivado command prompt.

```sh
xvlog -f rtl.f tb/topTB.v
xelab topTB -s cpu
xsim cpu -runall
```

With Icarus Verilog, use the same source list.

```sh
iverilog -g2012 -s topTB -o sim.vvp -f rtl.f tb/topTB.v
vvp sim.vvp
```

The testbench releases reset on a falling edge and checks both writes after they settle. A successful run prints `PASS: AND x8 = 4, OR x23 = 5`.

In the Vivado GUI, add all 12 files in `rtl/` as design sources, `memfile.mem` as a memory initialization file and `tb/topTB.v` as a simulation source. Each module is compiled once. The two multiplexers share a single module definition.

## Scope and limitations

- The ALU implements addition, subtraction, AND, OR and a sign-based less-than comparison. Signed overflow can affect the comparison.
- The load and store paths index data memory directly with the ALU result. Register x0 is writable.
- The decoder recognizes branches, but the program counter always advances by four.
- Only two instruction words are initialized. Later cycles can show unknown values. The alternate files in `examples/` are archived inputs and are not loaded by default.

