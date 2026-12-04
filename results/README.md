# Results

Logs and reports copied here after each tool run. Each file is replaced when
the run is repeated, so this folder always holds the latest numbers.

| file | what it holds |
|---|---|
| `booth_sim.log`, `array_sim.log` | VCS run: 12 corner cases and 65,536 pairs, 0 errors |
| `booth_dc.log`, `array_dc.log` | Design Compiler log of `booth_run-dc.tcl` and `array_run-dc.tcl` |
| `reports/*_area.rpt` | cell area, total and per block |
| `reports/*_timing.rpt` | critical path |
| `reports/*_power.rpt` | power estimate, total and per block |
| `reports/*_qor.rpt` | summary: levels of logic, slack, cell count, area |
| `dve_booth.png`, `dve_array.png` | DVE waveforms of the 12 corner cases, two's complement |

Layout and power reports from IC Compiler and PrimeTime will be added here
with the same `booth_` and `array_` prefixes.
