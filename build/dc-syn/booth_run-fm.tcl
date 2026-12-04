# equivalence check of the booth netlist against the rtl
# run from build/dc-syn after booth_run-dc.tcl: fm_shell -f booth_run-fm.tcl | tee booth_fm.log
file mkdir reports
set_app_var search_path "/apps/designlib/SAED90_EDK/SAED_EDK90nm/Digital_Standard_cell_Library/synopsys/models/ ../../src ."
set_app_var synopsys_auto_setup "true"
set_svf "booth_syn.svf"
read_db -technology_library "saed90nm_max.db"
read_sverilog -r "csa32.sv cpa16.sv booth_encoder.sv booth_ppgen.sv csa_tree_booth.sv booth_core.sv mul.sv" -work_library work
set_top r:/WORK/mul
read_ddc -i "./output/booth_syn.ddc"
set_top i:/WORK/mul
match
report_unmatched_points
verify
report_status > reports/booth_formality.rpt
quit
