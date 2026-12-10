# Clear previous verification session
clear -all

# Analyze original RTL
analyze -sv ../rtl/mem2.v
analyze -sv ../rtl/stack2.sv

# Analyze formal verification files
analyze -sv stack_assumptions.sv
analyze -sv stack_baseline_sva.sv
analyze -sv stack_bind.sv

# Elaborate top-level DUT
elaborate -top stack2

# Define clock
clock clk

# Define active-low reset
reset -expression {!reset_n}

# Set proof time limit
set_prove_time_limit 300s

# Run formal verification
prove -all

# Display verification results
report 
