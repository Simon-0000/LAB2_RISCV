restoreDesign $::env(PNR_SAVE_DIR)/riscv_voltus.enc.dat riscv_core
set_time_unit -picoseconds
set_analysis_view -update_timing

set_pg_library_mode -extraction_tech_file $::env(BE_QRC_LIB)/gpdk045.tch -celltype techonly -default_area_cap 0.5 -decap_cells DECAP* -filler_cells FILL* -power_pins {VDD 1.1} -ground_pins VSS
generate_pg_library -output $::env(PNR_REP_DIR)/power



