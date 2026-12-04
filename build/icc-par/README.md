# Place and route (IC Compiler)

| script | design |
|---|---|
| `booth_run-icc.tcl` | radix-4 Booth, Milkyway library `BoothLIB` |
| `array_run-icc.tcl` | array baseline, Milkyway library `ArrayLIB` |

Both scripts run the same steps: import the DC netlist and constraints,
floorplan, power plan, placement, clock tree, routing, fillers, then write
the routed netlist, the SDC, and the parasitics. The last lines write the
area, timing, and QoR reports to `reports/`.

The commands are in the main README, section 5. The Milkyway libraries and
the other files the tool creates here are not committed.
