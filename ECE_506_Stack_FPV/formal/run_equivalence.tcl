clear -all

set out /home/poojith/common/Desktop/ECE_506_Stack_FPV/reports/formal_equivalence
file mkdir $out

# Corrected RTL
analyze -sv ../rtl_corrected/mem2.v
analyze -sv ../rtl_corrected/stack2.sv

# Environmental assumptions and structural assertions
analyze -sv stack_assumptions.sv
analyze -sv stack_corrected_sva.sv
analyze -sv stack_bind.sv

# Independent reference model
analyze -sv stack_reference_model.sv
analyze -sv stack_reference_bind.sv

# Symbolic reference model
analyze -sv stack_symbolic_model.sv
analyze -sv stack_symbolic_bind.sv

# Design setup
elaborate -top stack2 -bbox_a 8192
clock clk
reset -formal {!reset_n} -bound 2

# Arbitrary but constant symbolic index
assume -constant u_symbolic_model.track_index

# Previously successful inductive lemmas
source stack_symbolic_lemmas.tcl
source stack_symbolic_memory.tcl
source stack_combined_invariant.tcl

set_proof_simplification on
