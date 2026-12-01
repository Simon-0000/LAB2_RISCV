onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate /riscv_core_tb/clk
add wave -noupdate /riscv_core_tb/rstn
add wave -noupdate -expand -group MEMORY -childformat {{/riscv_core_tb/DUT/id_stage/rf/regfile(0) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(1) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(2) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(3) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(4) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(5) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(6) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(7) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(8) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(9) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(10) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(11) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(12) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(13) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(14) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(15) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(16) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(17) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(18) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(19) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(20) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(21) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(22) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(23) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(24) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(25) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(26) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(27) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(28) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(29) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(30) -radix hexadecimal} {/riscv_core_tb/DUT/id_stage/rf/regfile(31) -radix hexadecimal}} -subitemconfig {/riscv_core_tb/DUT/id_stage/rf/regfile(0) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(1) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(2) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(3) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(4) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(5) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(6) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(7) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(8) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(9) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(10) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(11) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(12) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(13) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(14) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(15) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(16) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(17) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(18) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(19) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(20) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(21) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(22) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(23) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(24) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(25) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(26) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(27) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(28) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(29) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(30) {-height 16 -radix hexadecimal} /riscv_core_tb/DUT/id_stage/rf/regfile(31) {-height 16 -radix hexadecimal}} /riscv_core_tb/DUT/id_stage/rf/regfile
add wave -noupdate -expand -group MEMORY /riscv_core_tb/MEM0/mem
add wave -noupdate -expand -group IF->ID /riscv_core_tb/DUT/pc_temp_if_id
add wave -noupdate -expand -group IF->ID /riscv_core_tb/DUT/imem_read_temp
add wave -noupdate -expand -group ID->EX /riscv_core_tb/DUT/alu_op_temp
add wave -noupdate -expand -group ID->EX /riscv_core_tb/DUT/sign_temp
add wave -noupdate -expand -group ID->EX /riscv_core_tb/DUT/src_imm_temp
add wave -noupdate -expand -group ID->EX /riscv_core_tb/DUT/imm_temp
add wave -noupdate -expand -group ID->EX /riscv_core_tb/DUT/rs1_data_temp_fw_ex
add wave -noupdate -expand -group EX->MEM /riscv_core_tb/DUT/alu_result_temp_ex_me
add wave -noupdate -expand -group MEM->WB /riscv_core_tb/DUT/rd_data_temp_wb_id
add wave -noupdate -expand -group MEM->WB /riscv_core_tb/DUT/rd_addr_temp_wb_id
add wave -noupdate -expand -group MEM->WB /riscv_core_tb/DUT/wb_temp_wb_id
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 8} {6489 ns} 0} {{Cursor 9} {426 ns} 1}
quietly wave cursor active 1
configure wave -namecolwidth 319
configure wave -valuecolwidth 40
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {6437 ns} {6590 ns}
