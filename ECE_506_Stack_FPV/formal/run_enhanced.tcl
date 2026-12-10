clear -all

# Original RTL
analyze -sv ../rtl/mem2.v
analyze -sv ../rtl/stack2.sv

# Baseline verification environment
analyze -sv stack_assumptions.sv
analyze -sv stack_baseline_sva.sv
analyze -sv stack_bind.sv

# Enhanced verification environment
analyze -sv stack_reference_model.sv
analyze -sv stack_reference_bind.sv

# Same elaboration settings
elaborate -top stack2 -bbox_a 8192

# Same clock and reset settings
clock clk
reset -formal {!reset_n} -bound 2

# Same proof configuration
set_prove_time_limit 300s

prove -all

# Generate reports
file mkdir ../reports/formal_enhanced

report

report -file ../reports/formal_enhanced/fpv_report.txt
