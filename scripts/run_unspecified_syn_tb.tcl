catch {quit -sim}


if {![info exists tb_generics]} {
    set tb_generics ""
}

vmap -c
vmap gsclib045 /CMC/kits/cadence/GPDK045/simlib/gsclib045_slow

file mkdir syn
vlib syn/work
vmap work syn/work

vlog -work work ../implementation/syn/base_netlist/riscv.syn.v

vcom -2008 -work work ../sources/riscv_pkg.vhd
vcom -2008 -work work ../sources/dpm.vhd
vcom -2008 -work work ../sources/riscv_core_tb.vhd

eval vsim -t ps +no_notifier -sdfmax DUT=../implementation/syn/base_netlist/riscv.syn.sdf -L gsclib045 $tb_generics work.riscv_core_tb

add wave *
run -all
