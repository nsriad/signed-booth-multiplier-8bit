# 8-bit Signed Radix-4 Booth Multiplier

An 8-bit signed radix-4 Booth multiplier and a parallel array multiplier of the
same size, written in SystemVerilog and taken through the Synopsys flow in the
SAED 90 nm library. Both designs are compared on area, delay, power, and
power-delay product.

<div align="center">

![Top level](docs/figures/overview.png)

</div>

Booth encoding reads the multiplier two bits at a time, so it produces four
partial product rows instead of eight. The encoder and selector logic add some
cost back, so the project measures the net result instead of assuming it.
The dashed blocks in the figure mark where an approximate version would differ;
it is not part of this project.

**Result in short:** at 8 bits, the Booth design is 25.9% smaller in cell area
and needs 35.2% less wire, but its critical path is 29.6% longer and its
power-delay product 36.2% higher than the array baseline. Both designs pass
exhaustive simulation at RTL, after synthesis, and after layout.

## Designs

Both designs share one top level, `mul.sv`, with the same ports, the same
registers, the same type of carry-save adder tree, and the same final adder.
Only the partial product stage differs, which keeps the comparison fair. The
Booth core is used by default. Defining `ARRAY` switches `mul.sv` to the
array core, so each design is built and run through the flow separately.

<div align="center">

| design | partial products | rows | tree layers | how to select |
|---|---|---|---|---|
| Booth | radix-4 Booth encoder and selector | 4 plus a correction row | 3 | default |
| array | AND array with Baugh-Wooley terms | 8 plus a constant row | 4 | define `ARRAY` |

</div>

Ports: `clk`, `rst_n` (active low), signed `a[7:0]`, signed `b[7:0]`, signed
`product[15:0]`. Inputs and output are registered, so latency is two clocks.

<div align="center">

![Partial products](docs/figures/booth.png)

</div>

<div align="center">

![Reduction tree](docs/figures/csa_tree.png)

</div>

## Folder layout

```
src/            design sources and the testbench
build/vcs-src/       RTL simulation
build/dc-syn/        Design Compiler and Formality scripts; reports/ and output/
build/vcs-post-syn/  gate-level simulation of the synthesized netlist
build/icc-par/       IC Compiler scripts; layout, netlist, parasitics, reports/
build/vcs-post-par/  gate-level simulation of the routed netlist, activity files
build/pt-pwr/        PrimeTime PX scripts and power reports
docs/           figures
results/        simulation logs and tool reports used for the results below
```

### Source files

<div align="center">

| file | block in the top-level figure | used by |
|---|---|---|
| `mul.sv` | top level with Reg A, Reg B, Reg P | both |
| `booth_encoder.sv` | Booth encoder, one 3-bit group to `neg`, `one`, `two` | Booth |
| `booth_ppgen.sv` | PP generator, one 9-bit row | Booth |
| `csa_tree_booth.sv` | CSA tree, 5 rows to 2 in three layers | Booth |
| `booth_core.sv` | connects the encoders, PP generators, tree, and CPA | Booth |
| `array_core.sv` | AND array with Baugh-Wooley terms, tree, and CPA | array |
| `csa_tree_array.sv` | CSA tree, 9 rows to 2 in four layers | array |
| `csa32.sv` | one carry-save layer, three rows in and two out | both |
| `cpa16.sv` | final 16-bit carry-propagate adder | both |
| `mul_testbench.sv` | self-checking testbench | both |

</div>

## Requirements

- Synopsys VCS and DVE, Design Compiler, Formality, IC Compiler, and
  PrimeTime PX. The results were produced with release V-2023.12 (SP2 for
  VCS, SP5 for the others).
- The SAED 90 nm EDK. The scripts and the commands below read it from
  `/apps/designlib/SAED90_EDK/SAED_EDK90nm/`. On another machine, change this
  path in the tcl scripts and in the gate-level simulation commands.

Run the steps in order; each one reads the output of the step before it.

## 1. Functional verification (VCS, RTL)

Booth design:

```
cd build/vcs-src
vcs -sverilog -full64 -debug_acc+all ../../src/csa32.sv ../../src/cpa16.sv ../../src/booth_encoder.sv ../../src/booth_ppgen.sv ../../src/csa_tree_booth.sv ../../src/booth_core.sv ../../src/mul.sv ../../src/mul_testbench.sv
./simv | tee booth_sim.log
```

Array baseline (note `+define+ARRAY`):

```
cd build/vcs-src
vcs -sverilog -full64 -debug_acc+all +define+ARRAY ../../src/csa32.sv ../../src/cpa16.sv ../../src/csa_tree_array.sv ../../src/array_core.sv ../../src/mul.sv ../../src/mul_testbench.sv
./simv | tee array_sim.log
```

The testbench first runs 12 corner cases, such as `-128 * -128` and
`64 * -2`, and prints each one. It then checks all 65,536 input pairs against
`a * b`. A passing run ends with:

```
checked 12 corner cases and 65536 pairs, 0 errors
All tests completed successfully
```

The corner cases are saved to `mul.dump` for viewing in DVE.

## 2. Synthesis (Design Compiler)

```
cd build/dc-syn
dc_shell -f booth_run-dc.tcl | tee booth_dc.log
dc_shell -f array_run-dc.tcl | tee array_dc.log
```

Reports go to `build/dc-syn/reports/` and the netlist to
`build/dc-syn/output/`. See [`build/dc-syn/README.md`](build/dc-syn/README.md).

## 3. Formal verification (Formality)

```
cd build/dc-syn
fm_shell -f booth_run-fm.tcl | tee booth_fm.log
fm_shell -f array_run-fm.tcl | tee array_fm.log
```

A passing check reports `Verification SUCCEEDED`. The status goes to
`reports/booth_formality.rpt` and `reports/array_formality.rpt`.

## 4. Post-synthesis simulation (VCS, gate level)

The same testbench runs on the synthesized netlist.

```
cd build/vcs-post-syn
vcs -full64 -sverilog -debug_acc+all /apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/verilog/saed90nm.v ../dc-syn/output/booth_syn.sv ../../src/mul_testbench.sv
./simv | tee booth_post_syn.log

vcs -full64 -sverilog -debug_acc+all +define+ARRAY /apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/verilog/saed90nm.v ../dc-syn/output/array_syn.sv ../../src/mul_testbench.sv
./simv | tee array_post_syn.log
```

Both logs should end with `checked 12 corner cases and 65536 pairs, 0 errors`.

## 5. Place and route (IC Compiler)

```
cd build/icc-par
icc_shell -shared_license -f booth_run-icc.tcl | tee booth_icc.log
exit
icc_shell -shared_license -f array_run-icc.tcl | tee array_icc.log
exit
```

Each run writes the routed netlist (`booth_par.sv`), the parasitics
(`booth_par.sbpf.max`), and the area, timing, and QoR reports in `reports/`.
To run a design again, remove its library first (`rm -rf BoothLIB` or
`rm -rf ArrayLIB`).

## 6. Post-layout simulation (VCS, gate level)

Two runs per design: one full check of the routed netlist, and one power run
(`+define+POWER`) that stops after the 12 corner cases, so that the waveform
file holds only those cases for the power analysis.

```
cd build/vcs-post-par
vcs -full64 -sverilog -debug_acc+all ../../src/mul_testbench.sv ../icc-par/booth_par.sv /apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/verilog/saed90nm.v
./simv | tee booth_post_par.log
vcs -full64 -sverilog -debug_acc+all +define+POWER ../../src/mul_testbench.sv ../icc-par/booth_par.sv /apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/verilog/saed90nm.v
./simv
cp mul.dump booth_inter.vcd
vcd2saif -input booth_inter.vcd -output booth_inter.bsaif

vcs -full64 -sverilog -debug_acc+all +define+ARRAY ../../src/mul_testbench.sv ../icc-par/array_par.sv /apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/verilog/saed90nm.v
./simv | tee array_post_par.log
vcs -full64 -sverilog -debug_acc+all +define+ARRAY +define+POWER ../../src/mul_testbench.sv ../icc-par/array_par.sv /apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/verilog/saed90nm.v
./simv
cp mul.dump array_inter.vcd
vcd2saif -input array_inter.vcd -output array_inter.bsaif
```

## 7. Power analysis (PrimeTime PX)

```
cd build/pt-pwr
export LD_PRELOAD=/lib64/libk5crypto.so.3:/apps/synopsys2023/icc/V-2023.12-SP5/etc/Python/lib/libffi.so.6
pt_shell -f booth_run-pt.tcl | tee booth_pt.log
pt_shell -f array_run-pt.tcl | tee array_pt.log
unset LD_PRELOAD
```

Average power goes to `booth_pwr_average.rpt` and `array_pwr_average.rpt`, and
time-based power to `booth_power_timebased.rpt` and `array_power_timebased.rpt`.

## Results

Both designs pass every check: RTL, post-synthesis, and post-layout simulation
(12 corner cases and all 65,536 input pairs, 0 errors), and Formality
(48 of 48 compare points equivalent). Logs and reports are in
[`results/`](results/README.md).

Final numbers after place and route, SAED 90 nm `saed90nm_max`, 20 ns clock.
Area, net length, and delay come from the IC Compiler area, QoR, and timing
reports, and power from PrimeTime PX (averaged, with activity from the
post-layout simulation of the 12 corner cases).

<div align="center">

| | Booth | array | Booth vs array |
|---|---|---|---|
| cell area (um^2) | 4620.0 | 6237.4 | -25.9% |
| cells | 316 | 449 | -29.6% |
| net length (um) | 9103.0 | 14049.7 | -35.2% |
| critical path (ns) | 10.42 | 8.04 | +29.6% |
| average power (uW) | 51.9 | 49.4 | +5.1% |
| PDP (pJ) | 0.541 | 0.397 | +36.2% |

</div>

<div align="center">

<img src="docs/figures/plot_compare.png" alt="Booth relative to array" width="470">

</div>

The Booth design is about a quarter smaller, because its CSA tree reduces five
rows instead of nine. It is slower: the encoder and partial product generator
take longer than one AND gate, and its critical path enters the ripple-carry
CPA at bit 1 instead of bit 5. It uses slightly more power, because it leaks
less (16.0 against 21.0 uW) but switches more inside the tree and the CPA.

Cell area by block after synthesis, and the critical path after layout split
by segment:

<div align="center">

<img src="docs/figures/plot_area.png" alt="Area by block" width="480">

</div>

<div align="center">

<img src="docs/figures/plot_path.png" alt="Critical path by segment" width="520">

</div>

Averaged power by block after layout:

<div align="center">

<img src="docs/figures/plot_power.png" alt="Power by block" width="465">

</div>

Routed layouts (filler cells hidden; each view is fitted to its own core, so
the two are not to the same scale):

<div align="center">

| Booth | array |
|---|---|
| ![Booth layout](results/layout_booth.png) | ![Array layout](results/layout_array.png) |

</div>

## How the designs work

### Radix-4 Booth

Append `b[-1] = 0` to the multiplier and read overlapping groups
`(b[2i+1], b[2i], b[2i-1])`. Each group gives one digit
`d = -2*b[2i+1] + b[2i] + b[2i-1]` in `{-2,-1,0,+1,+2}`, so

```
product = sum over i of d[i] * a * 4^i
```

The encoder turns each digit into three control bits:

<div align="center">

| group | digit | neg | one | two | row |
|---|---|---|---|---|---|
| 000 | 0 | 0 | 0 | 0 | 0 |
| 001 | +1 | 0 | 1 | 0 | +a |
| 010 | +1 | 0 | 1 | 0 | +a |
| 011 | +2 | 0 | 0 | 1 | +2a |
| 100 | -2 | 1 | 0 | 1 | -2a |
| 101 | -1 | 1 | 1 | 0 | -a |
| 110 | -1 | 1 | 1 | 0 | -a |
| 111 | 0 | 0 | 0 | 0 | 0 |

</div>

A negative digit inverts its row and adds a correction bit of 1 in column `2i`.
Those four correction bits form a fifth row into the tree.

### Baugh-Wooley array

For signed operands the AND array has partial products with a negative weight:
`a[7] & b[j]` and `a[i] & b[7]`. Using `-x * 2^k = ~x * 2^k - 2^k`, those terms
are inverted and the leftover constants add up to `2^15 + 2^8` modulo `2^16`,
which is the single constant row `16'h8100`.

### Reduction

Each `csa32` layer computes `s = x ^ y ^ z` and `c = (xy | xz | yz) << 1`, so a
carry never ripples inside a layer. Layers repeat until two rows are left, and
the 16-bit CPA adds them. Its carry-out is dropped, because a signed 8x8
product always fits in 16 bits.

## References

1. W. Liu, L. Qian, C. Wang, H. Jiang, J. Han, and F. Lombardi, "Design of
   approximate radix-4 Booth multipliers for error-tolerant computing," *IEEE
   Transactions on Computers*, vol. 66, no. 8, pp. 1435-1441, Aug. 2017.
2. W.-C. Yeh and C.-W. Jen, "High-speed Booth encoded parallel multiplier
   design," *IEEE Transactions on Computers*, vol. 49, no. 7, pp. 692-701,
   July 2000.
3. C. S. Wallace, "A suggestion for a fast multiplier," *IEEE Transactions on
   Electronic Computers*, vol. EC-13, no. 1, pp. 14-17, Feb. 1964.
4. C. R. Baugh and B. A. Wooley, "A two's complement parallel array
   multiplication algorithm," *IEEE Transactions on Computers*, vol. C-22,
   no. 12, pp. 1045-1047, Dec. 1973.

## License

MIT. See [LICENSE](LICENSE).
