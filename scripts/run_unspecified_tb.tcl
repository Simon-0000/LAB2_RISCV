catch {quit -sim}
cd [file dirname [info script]]

set work "work"
set srcD "../sources"

if {![info exists tb_generics]} {
    set tb_generics ""
}

vmap -c
vlib $work
vmap work $work

vcom -2008 -work work $srcD/riscv_pkg.vhd
vcom -2008 -work work $srcD/riscv_half_adder.vhd
vcom -2008 -work work $srcD/riscv_full_adder.vhd
vcom -2008 -work work $srcD/riscv_adder.vhd
vcom -2008 -work work $srcD/riscv_alu.vhd
vcom -2008 -work work $srcD/riscv_pc.vhd
vcom -2008 -work work $srcD/riscv_rf.vhd
vcom -2008 -work work $srcD/dpm.vhd
vcom -2008 -work work $srcD/pipeline_if.vhd
vcom -2008 -work work $srcD/pipeline_id.vhd
vcom -2008 -work work $srcD/pipeline_ex.vhd
vcom -2008 -work work $srcD/pipeline_me.vhd
vcom -2008 -work work $srcD/pipeline_wb.vhd
vcom -2008 -work work $srcD/data_forwarding_handler.vhd
vcom -2008 -work work $srcD/riscv_core.vhd
vcom -2008 -work work $srcD/*_tb.vhd

eval vsim $tb_generics work.$tb

if {[info exists wave_file]} {
    do $wave_file
} else {
    add wave *
}
run -all