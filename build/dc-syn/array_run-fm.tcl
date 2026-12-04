# equivalence check of the array netlist against the rtl
# -vcs "+define+ARRAY" makes mul.sv use array_core, as in array_run-dc.tcl
# run from build/dc-syn after array_run-dc.tcl: fm_shell -f array_run-fm.tcl | tee array_fm.log
file mkdir reports
set_app_var search_path "/apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/synopsys/models/ ../../src ."
set_app_var synopsys_auto_setup "true"
set_svf "array_syn.svf"
read_db -technology_library "saed90nm_max.db"
read_sverilog -r "csa32.sv cpa16.sv csa_tree_array.sv array_core.sv mul.sv" -work_library work -vcs "+define+ARRAY"
set_top r:/WORK/mul
read_ddc -i "./output/array_syn.ddc"
set_top i:/WORK/mul
match
report_unmatched_points
verify
report_status > reports/array_formality.rpt
quit
