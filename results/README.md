# Results

Logs and reports from each step of the flow, for both designs. Each file is
replaced when the step is run again.

| file | step |
|---|---|
| `*_sim.log` | RTL simulation (VCS) |
| `*_dc.log`, `reports/*_{area,timing,power,qor}.rpt` | synthesis (Design Compiler) |
| `*_fm.log`, `reports/*_formality.rpt` | equivalence check (Formality) |
| `*_post_syn.log` | gate-level simulation of the synthesized netlist |
| `*_icc.log`, `reports/*_par_{area,timing,qor}.rpt` | place and route (IC Compiler) |
| `*_post_par.log` | gate-level simulation of the routed netlist |
| `*_pt.log`, `reports/*_pwr_average.rpt`, `reports/*_power_timebased.rpt` | power (PrimeTime PX) |
| `dve_booth.png`, `dve_array.png` | DVE waveforms of the 12 corner cases |
| `layout_booth.png`, `layout_array.png` | routed layouts in IC Compiler, filler cells hidden |

`*` is `booth` or `array`.
