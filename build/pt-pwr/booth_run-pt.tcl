# power analysis of the radix-4 booth design after layout
# needs ../icc-par/booth_par.sv, ../icc-par/booth_par.sbpf.max and ../vcs-post-par/booth_inter.vcd, booth_inter.bsaif
# run from build/pt-pwr: pt_shell -f booth_run-pt.tcl | tee booth_pt.log
set search_path "/apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/synopsys/models/"
set target_library "saed90nm_max.db"
set link_path "* $target_library"
set power_enable_analysis "true"
read_verilog "../icc-par/booth_par.sv"
current_design "mul"
link
set power_analysis_mode "averaged"
read_saif "../vcs-post-par/booth_inter.bsaif" -strip_path "mul_testbench/mul_calc"
report_switching_activity -list_not_annotated
read_parasitics -increment -format sbpf "../icc-par/booth_par.sbpf.max"
report_power -verbose -hierarchy
report_power -verbose -hierarchy > booth_pwr_average.rpt
set power_analysis_mode "time_based"
read_vcd "../vcs-post-par/booth_inter.vcd" -strip_path "mul_testbench/mul_calc"
report_switching_activity -list_not_annotated
read_parasitics -increment -format sbpf "../icc-par/booth_par.sbpf.max"
report_power -verbose -hierarchy
report_power -verbose -hierarchy > booth_power_timebased.rpt
quit
