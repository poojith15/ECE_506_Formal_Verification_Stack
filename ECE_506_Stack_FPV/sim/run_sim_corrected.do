file mkdir ../reports/simulation_corrected

transcript file ../reports/simulation_corrected/simulation.log

if {![file exists work]} {
    vlib work
}

vmap work work

# Compile corrected RTL
vlog +cover=bcesft ../rtl_corrected/mem2.v

vlog -sv +cover=bcesft ../rtl_corrected/stack2.sv stack_tb.sv

# Use the same seed as baseline simulation
vsim -coverage -voptargs=+acc work.stack_tb +SEED=506

log -r /*
add wave -r /stack_tb/dut/*

coverage save -onexit ../reports/simulation_corrected/stack.ucdb

run -all

# Detailed code coverage
coverage report -details -code bcesft -instance=/stack_tb/dut -recursive -output ../reports/simulation_corrected/code_coverage.txt

# Code coverage summary
coverage report -summary -code bcesft -instance=/stack_tb/dut -recursive -output ../reports/simulation_corrected/code_coverage_summary.txt

# Functional coverage
coverage report -details -cvg -output ../reports/simulation_corrected/functional_coverage.txt

# Combined coverage
coverage report -details -output ../reports/simulation_corrected/coverage.txt

coverage save ../reports/simulation_corrected/stack.ucdb


