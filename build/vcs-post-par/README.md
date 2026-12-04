# Post-layout simulation (VCS)

Gate-level simulation of the routed netlist from IC Compiler. Each design
runs twice: once over all input pairs, and once with `+define+POWER`, which
stops after the 12 corner cases. The waveform of the power run is converted
to `booth_inter.vcd` / `booth_inter.bsaif` (and `array_` for the baseline)
for PrimeTime.

The commands are in the main README, section 6. The waveform and activity
files are not committed.
