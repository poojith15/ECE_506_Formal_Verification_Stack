clear -all

set out /home/poojith/common/Desktop/ECE_506_Stack_FPV/reports/formal_symbolic

file mkdir $out

analyze -sv ../rtl_corrected/mem2.v
analyze -sv ../rtl_corrected/stack2.sv

analyze -sv stack_assumptions.sv
analyze -sv stack_corrected_sva.sv
analyze -sv stack_bind.sv

analyze -sv stack_symbolic_model.sv
analyze -sv stack_symbolic_bind.sv

elaborate -top stack2 -bbox_a 8192

clock clk
reset -formal {!reset_n} -bound 2

set_prove_time_limit 120s

prove -all

report -file $out/fpv_report.txt -force
