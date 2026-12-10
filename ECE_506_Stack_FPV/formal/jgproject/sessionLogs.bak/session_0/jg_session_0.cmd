# ----------------------------------------
# Jasper Version Info
# tool      : Jasper 2024.06
# platform  : Linux 3.10.0-1160.119.1.el7.x86_64
# version   : 2024.06p002 64 bits
# build date: 2024.09.02 16:28:38 UTC
# ----------------------------------------
# started   : 2026-12-10 01:35:48 PST
# hostname  : mo.ece.pdx.edu.(none)
# pid       : 9187
# arguments : '-label' 'session_0' '-console' '//127.0.0.1:35835' '-style' 'windows' '-data' 'AAAAoHicVYzLCYAwEERfBMFi1ApswgpEhYAQo/gDT1qqncSNkkPmMjuPnVFAdTnn+KSe36kUsXxOYlLfkUMayuHFFzIKNDOH3DkLO5aGlZORjgnDQC9Ei1taySWbEPMtvOFoEV8=' '-proj' '/home/poojith/common/Desktop/ECE_506_Stack_FPV/formal/jgproject/sessionLogs/session_0' '-init' '-hidden' '/home/poojith/common/Desktop/ECE_506_Stack_FPV/formal/jgproject/.tmp/.initCmds.tcl' 'run_symbolic_final.tcl'
clear -all

set out /home/poojith/common/Desktop/ECE_506_Stack_FPV/reports/formal_symbolic_final
file mkdir $out

# 1. Analyze corrected RTL
analyze -sv ../rtl_corrected/mem2.v
analyze -sv ../rtl_corrected/stack2.sv

# 2. Analyze verification environment
analyze -sv stack_assumptions.sv
analyze -sv stack_corrected_sva.sv
analyze -sv stack_bind.sv
analyze -sv stack_symbolic_model.sv
analyze -sv stack_symbolic_bind.sv

# 3. Initialize formal coverage
check_cov -init \
    -model {statement branch expression toggle} \
    -type {coi proof} \
    -covdut {stack2} \
    -exclude_bind_hierarchies \
    -enable_prove_based_proof_core

# 4. Elaborate design
elaborate -top stack2 -bbox_a 8192

clock clk
reset -formal {!reset_n} -bound 2

# 5. Configure symbolic tracking
assume -constant u_symbolic_model.track_index

set_proof_simplification on

# 6. Load inductive invariants
source stack_symbolic_lemmas.tcl
source stack_symbolic_memory.tcl
source stack_combined_invariant.tcl

# 7. Prove depth and pointer lemmas
prove -property {
    lemma_sym_depth
    lemma_sym_spw
    lemma_sym_spr
} -time_limit 60s

# 8. Prove combined inductive invariant
prove -property {ast_combined_invariant} \
    -with_proven -time_limit 300s

# 9. Prove symbolic top correctness
prove -property {
    stack2.u_symbolic_model.ast_symbolic_top
} -with_proven -time_limit 60s

# 10. Prove individual data and memory lemmas
prove -property {
    lemma_sym_second*
    lemma_sym_third*
    lemma_sym_memory
} -with_proven -time_limit 60s

# 11. Complete all assertions and covers
prove -all -with_proven -time_limit 120s

# 12. Save final FPV report
report -file $out/fpv_report.txt -force

# 13. Measure formal coverage
check_cov -measure -type {coi proof}

# 14. Generate COI coverage report
check_cov -report -type checker \
    -checker_mode coi \
    -report_file $out/coi_coverage.txt -force

# 15. Generate proof-core coverage report
check_cov -report -type checker \
    -checker_mode proof \
    -report_file $out/proof_core_coverage.txt -force
check_cov -report -type checker -report_file $out/proof_core_coverage.txt -force
check_cov -save $out/coverage.db -force
