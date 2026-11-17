catch {quit -sim}


if {![info exists tb_generics]} {
    set tb_generics ""
}

vmap -c
vmap gsclib045 /CMC/kits/cadence/GPDK045/simlib/gsclib045_slow

file mkdir pnr
vlib pnr/work
vmap work pnr/work

vlog -work work ../implementation/pnr/base_netlist/riscv.pnr.v

vcom -2008 -work work ../sources/riscv_pkg.vhd
vcom -2008 -work work ../sources/dpm.vhd
vcom -2008 -work work ../sources/riscv_core_tb.vhd

eval vsim -t ps -sdfmax DUT=../implementation/pnr/base_netlist/riscv.pnr.sdf -L gsclib045 $tb_generics work.riscv_core_tb

add wave *
run -all
