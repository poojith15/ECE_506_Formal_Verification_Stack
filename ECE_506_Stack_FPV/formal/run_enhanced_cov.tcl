clear -all

set out /home/poojith/common/Desktop/ECE_506_Stack_FPV/reports/formal_enhanced_cov
file mkdir $out

analyze -sv ../rtl/mem2.v
analyze -sv ../rtl/stack2.sv
analyze -sv stack_assumptions.sv
analyze -sv stack_baseline_sva.sv
analyze -sv stack_bind.sv
analyze -sv stack_reference_model.sv
analyze -sv stack_reference_bind.sv

# Initialize formal coverage before elaboration
check_cov -init \
    -model {statement branch expression toggle} \
    -type {coi proof} \
    -covdut {stack2} \
    -exclude_bind_hierarchies \
    -enable_prove_based_proof_core

elaborate -top stack2 -bbox_a 8192

clock clk
reset -formal {!reset_n} -bound 2

set_prove_time_limit 300s

prove -all

# Assertion report
report -file $out/fpv_report.txt

# Measure formal coverage
check_cov -measure -type {coi proof}

# COI coverage
check_cov -report \
    -type checker \
    -checker_mode coi \
    -report_file $out/coi_coverage.txt

# Proof core coverage
check_cov -report \
    -type checker \
    -report_file $out/proof_core_coverage.txt

# Save coverage database
check_cov -save $out/coverage.db -force
