file mkdir ../reports/simulation
transcript file ../reports/simulation/simulation.log
if {![file exists work]} {vlib work}
vmap work work
vlog +cover=bcesft ../rtl/mem2.v
vlog -sv +cover=bcesft ../rtl/stack2.sv stack_tb.sv
vsim -coverage -voptargs=+acc work.stack_tb +SEED=506
log -r /*
add wave -r /stack_tb/dut/*
coverage save -onexit ../reports/simulation/stack.ucdb
run -all
coverage report -details -output ../reports/simulation/coverage.txt
