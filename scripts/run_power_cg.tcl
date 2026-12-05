restoreDesign $::env(PNR_DIR)/save_cg/riscv.enc.dat riscv_core
set_time_unit -picoseconds
set_analysis_view -update_timing

set_power_analysis_mode -reset
set_power_analysis_mode -method static -corner max -create_binary_db true -write_static_currents true

read_activity_file -reset
read_activity_file -format VCD -scope riscv_core_tb/DUT -start 24ns -end 1257ns $::env(PNR_DIR)/riscv_cg.pnr.vcd

report_power -outfile $::env(PNR_CG_REP_DIR)/riscv.pwr.rpt
exit