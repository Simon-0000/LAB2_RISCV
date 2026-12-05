#---------------------------------- INITIALISATION
set init_lef_file [list $::env(BE_LEF_LIB)/gsclib045_tech.lef $::env(BE_LEF_LIB)/gsclib045_macro.lef]
set init_verilog $::env(SYN_CG_NET_DIR)/riscv.syn.v
set init_design_settop 1
set init_top_cell riscv_core

set init_gnd_net VSS
set init_pwr_net VDD

set init_mmmc_file $::env(CONST_DIR)/mmmc.tcl

init_design

#---------------------------------- FLOORPLAN
floorPlan -site CoreSite -r 0.9 0.6 1 1 1 1

#---------------------------------- ALIMENTATION
globalNetConnect VDD -type pgpin -pin VDD -inst * -override
globalNetConnect VSS -type pgpin -pin VSS -inst * -override
globalNetConnect VDD -type tiehi -inst * -override
globalNetConnect VSS -type tielo -inst * -override

addStripe -nets VDD -layer Metal1 -direction vertical -width 0.6 -number_of_sets 1 -start_from left -start_offset -0.8
addStripe -nets VSS -layer Metal1 -direction vertical -width 0.6 -number_of_sets 1 -start_from right -start_offset -0.8

sroute -nets { VDD VSS } -connect { corePin floatingStripe }

#---------------------------------- PLACEMENT DES PINS
setPinAssignMode -pinEditInBatch true

# Haut : horloge, reset, test, imem (adresse et enable)
editPin -pin [list i_clk i_rstn i_scan_en i_test_mode i_tdi o_tdo o_imem_en o_imem_addr*] -edge 1 -layer 4 -spreadType SIDE -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise -pinWidth 0.08 -pinDepth 0.335 -fixOverlap 1

# Gauche : imem (lecture)
editPin -pin i_imem_read* -edge 0 -layer 3 -spreadType SIDE -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise -pinWidth 0.08 -pinDepth 0.335 -fixOverlap 1

# Droite : dmem (contrôle, adresse et lecture)
editPin -pin [list o_dmem_en o_dmem_we o_dmem_addr* i_dmem_read*] -edge 2 -layer 3 -spreadType SIDE -offsetEnd 2 -offsetStart 2 -spreadDirection clockwise -pinWidth 0.08 -pinDepth 0.335 -fixOverlap 1

# Bas : dmem (écriture)
editPin -pin o_dmem_write* -edge 3 -layer 4 -spreadType SIDE -offsetEnd 2 -offsetStart 2 -spreadDirection counterclockwise -pinWidth 0.08 -pinDepth 0.335 -fixOverlap 1

setPinAssignMode -pinEditInBatch false

#---------------------------------- PLACEMENT DES CELLULES
timeDesign -prePlace -outDir $::env(PNR_CG_REP_DIR)/timing
setDesignMode -process 45 -flowEffort standard
setPlaceMode -timingDriven true -place_global_cong_effort auto -place_global_reorder_scan false
deleteAllScanCells
place_opt_design

#---------------------------------- ARBRE D'HORLOGE (CTS)
set_ccopt_property buffer_cells [list CLKBUFX20 CLKBUFX16 CLKBUFX12 CLKBUFX8 CLKBUFX6 CLKBUFX4 CLKBUFX3 CLKBUFX2]
set_ccopt_property inverter_cells [list CLKINVX20 CLKINVX6 CLKINVX8 CLKINVX16 CLKINVX12 CLKINVX4 CLKINVX3 CLKINVX2 CLKINVX1]
set_ccopt_property use_inverters true
set_ccopt_property clock_gating_cells TLATNTSCA*
clock_opt_design

optDesign -postCTS
timeDesign -postCTS -outDir $::env(PNR_CG_REP_DIR)/timing
timeDesign -hold -postCTS -outDir $::env(PNR_CG_REP_DIR)/timing

#---------------------------------- ROUTAGE
addFiller -cell FILL64 FILL32 FILL16 FILL8 FILL4 FILL2 FILL1 -prefix FILLER
setNanoRouteMode -quiet -routeWithTimingDriven true
setNanoRouteMode -routeWithSIDriven true
routeDesign -globalDetail

#---------------------------------- OPTIMISATION POST-ROUTAGE
setExtractRCMode -engine postRoute
extractRC
setAnalysisMode -analysisType onChipVariation
setAnalysisMode -cppr both
optDesign -postRoute -setup -hold -outDir $::env(PNR_DIR)/opt

#---------------------------------- DRC
set_verify_drc_mode -report $::env(PNR_CG_REP_DIR)/riscv.drc.rpt
verify_drc
verifyConnectivity -type all -report $::env(PNR_CG_REP_DIR)/riscv.con.rpt

editSelect -net {VDD VSS} -type Special
editTrim
editDeselect
verifyConnectivity -type all -report $::env(PNR_CG_REP_DIR)/riscv.con.rpt

#---------------------------------- STA
timeDesign -postRoute -outDir $::env(PNR_CG_REP_DIR)/timing
report_timing > $::env(PNR_CG_REP_DIR)/riscv.tim.rpt
timeDesign -postRoute -hold -outDir $::env(PNR_CG_REP_DIR)/timing
report_timing -early > $::env(PNR_CG_REP_DIR)/riscv.tim.hold.rpt

#---------------------------------- SAUVEGARDE
file mkdir $::env(PNR_DIR)/save_cg
saveDesign $::env(PNR_DIR)/save_cg/riscv.enc
saveNetlist $::env(PNR_CG_NET_DIR)/riscv.pnr.v
write_sdf -version 2.1 -target_application verilog -interconn noport $::env(PNR_CG_NET_DIR)/riscv.pnr.sdf