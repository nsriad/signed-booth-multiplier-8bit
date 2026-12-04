# power analysis of the array baseline after layout
# needs ../icc-par/array_par.sv, ../icc-par/array_par.sbpf.max and ../vcs-post-par/array_inter.vcd, array_inter.bsaif
# run from build/pt-pwr: pt_shell -f array_run-pt.tcl | tee array_pt.log
set search_path "/apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/synopsys/models/"
set target_library "saed90nm_max.db"
set link_path "* $target_library"
set power_enable_analysis "true"
read_verilog "../icc-par/array_par.sv"
current_design "mul"
link
set power_analysis_mode "averaged"
read_saif "../vcs-post-par/array_inter.bsaif" -strip_path "mul_testbench/mul_calc"
report_switching_activity -list_not_annotated
read_parasitics -increment -format sbpf "../icc-par/array_par.sbpf.max"
report_power -verbose -hierarchy
report_power -verbose -hierarchy > array_pwr_average.rpt
set power_analysis_mode "time_based"
read_vcd "../vcs-post-par/array_inter.vcd" -strip_path "mul_testbench/mul_calc"
report_switching_activity -list_not_annotated
read_parasitics -increment -format sbpf "../icc-par/array_par.sbpf.max"
report_power -verbose -hierarchy
report_power -verbose -hierarchy > array_power_timebased.rpt
quit
