clear -all

# Analyze original RTL
analyze -sv ../rtl/mem2.v
analyze -sv ../rtl/stack2.sv

# Analyze formal verification environment
analyze -sv stack_assumptions.sv
analyze -sv stack_baseline_sva.sv
analyze -sv stack_bind.sv

# Elaborate without black-boxing the memory
elaborate -top stack2 -bbox_a 8192

# Clock and formal reset
clock clk
reset -formal {!reset_n} -bound 2

# Proof configuration
set_prove_time_limit 300s

# Prove all properties
prove -all

# Generate reports
file mkdir ../reports/formal_baseline_full

report

report -file ../reports/formal_baseline_full/fpv_report.txt


