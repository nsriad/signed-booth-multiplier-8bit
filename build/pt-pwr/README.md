# Power analysis (PrimeTime PX)

| script | design |
|---|---|
| `booth_run-pt.tcl` | radix-4 Booth |
| `array_run-pt.tcl` | array baseline |

Each script reads the routed netlist and parasitics from `../icc-par` and the
switching activity from `../vcs-post-par`, then reports averaged power
(`*_pwr_average.rpt`) and time-based power (`*_power_timebased.rpt`).

The commands are in the main README, section 7.
