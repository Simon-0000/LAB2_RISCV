#---------------------------------- CONFIGURATION
cd $::env(IMP_DIR)
set_db information_level 9
set_db hdl_vhdl_read_version 2008
set_db init_hdl_search_path $::env(SRC_DIR)
set_db init_lib_search_path [list $::env(FE_TIM_LIB) $::env(BE_QRC_LIB) $::env(BE_LEF_LIB)]
read_libs -max_libs slow_vdd1v0_basicCells.lib -min_libs fast_vdd1v0_basicCells.lib
read_physical -lef [list gsclib045_tech.lef gsclib045_macro.lef]
read_qrc gpdk045.tch
set_db interconnect_mode ple

#---------------------------------- LECTURE DU VHDL
read_hdl -library work -vhdl ../sources/riscv_pkg.vhd              
read_hdl -library work -vhdl ../sources/riscv_half_adder.vhd       
read_hdl -library work -vhdl ../sources/riscv_full_adder.vhd       
read_hdl -library work -vhdl ../sources/riscv_adder.vhd            
read_hdl -library work -vhdl ../sources/riscv_alu.vhd              
read_hdl -library work -vhdl ../sources/riscv_pc.vhd               
read_hdl -library work -vhdl ../sources/riscv_rf.vhd               
read_hdl -library work -vhdl ../sources/pipeline_if.vhd            
read_hdl -library work -vhdl ../sources/pipeline_id.vhd            
read_hdl -library work -vhdl ../sources/pipeline_ex.vhd            
read_hdl -library work -vhdl ../sources/pipeline_me.vhd            
read_hdl -library work -vhdl ../sources/pipeline_wb.vhd            
read_hdl -library work -vhdl ../sources/data_forwarding_handler.vhd
read_hdl -library work -vhdl ../sources/riscv_core.vhd

#---------------------------------- ÉLABORATION AVEC CLOCK GATING
set_db lp_insert_clock_gating true
elaborate riscv_core
check_design -unresolved

read_sdc $::env(CONST_DIR)/riscv.sdc
report_timing -lint > $::env(SYN_CG_REP_DIR)/riscv.timing_lint.rpt
report_clocks > $::env(SYN_CG_REP_DIR)/riscv.clk.rpt
report_clocks -generated >> $::env(SYN_CG_REP_DIR)/riscv.clk.rpt

#----------------------------------SYNTHESE GENERIQUE:
set_db syn_generic_effort high
syn_generic riscv_core
write_hdl > $::env(SYN_CG_NET_DIR)/riscv.syn_gen.v


#---------------------------------- Association des cellules standards:
set_db syn_map_effort high
syn_map riscv_core
write_hdl > $::env(SYN_CG_NET_DIR)/riscv.syn_map.v


#---------------------------------- Optimisations du système:
set_db syn_opt_effort high
syn_opt riscv_core
write_hdl > $::env(SYN_CG_NET_DIR)/riscv.syn_opt.v


#---------------------------------- NETLIST
write_hdl > $::env(SYN_CG_NET_DIR)/riscv.syn.v
write_sdf -nonegchecks -setuphold split -version 2.1 > $::env(SYN_CG_NET_DIR)/riscv.syn.sdf
write_sdc > $::env(CONST_DIR)/riscv.syn_cg.sdc

#---------------------------------- RAPPORTS
report_timing > $::env(SYN_CG_REP_DIR)/riscv.syn.timing.rpt
report_area > $::env(SYN_CG_REP_DIR)/riscv.syn.area.rpt
report_gates > $::env(SYN_CG_REP_DIR)/riscv.syn.gates.rpt
report_power > $::env(SYN_CG_REP_DIR)/riscv.syn.power.rpt


