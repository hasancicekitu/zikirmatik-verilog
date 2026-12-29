# Zikirmatik | Two-digit BCD tally counter

A Verilog adaptation of a Logisim 2.7.1 digital logic course project. The original team design used D flip-flops and two seven-segment displays. The original BCD-to-seven-segment gate design was my individual contribution. This repository contains an AI-assisted RTL port and an independent SystemVerilog testbench.

## Design

Each rising edge of a synchronized, debounced count input increments the display once. Holding count high leaves the value unchanged. Both digits share clk. The units digit enables the tens digit on a 9-to-0 transition, replacing the inverted carry clock in the schematic. The count wraps at 99.

Assert active-high asynchronous reset before use. Release reset synchronously. Holding count high through reset produces one count at the first rising clock edge after release.

| Signal | Meaning |
|---|---|
| clk | System clock |
| count, reset | Active-high controls |
| tens, ones | Separate four-bit BCD digits |
| seg_tens, seg_ones | Active-high abcdefg, bit 6 is a |

The decoder uses Boolean equations and blanks inputs 10–15. For example, 42 drives 0x33 on the left and 0x6D on the right. A physical board needs pin constraints, input conditioning and possibly multiplexing or polarity inversion.

## Reproduce

From the repository root with Verilator 5 and Yosys installed:

~~~sh
verilator --binary --timing --top-module test zikirmatik.v test.sv
./obj_dir/Vtest
yosys -p 'read_verilog zikirmatik.v; synth -top zikirmatik; check -assert'
~~~

The testbench compares every decoder input against a lookup table and checks both digits during 205 presses with held and released intervals, two rollovers and asynchronous reset. Verification covers RTL simulation and generic synthesis. Physical hardware and gate-for-gate Logisim equivalence have not been tested.
