# Second logical stack entry in states A, B and C
assert -name lemma_sym_second_reg {
    @(posedge clk) disable iff (!reset_n)
    (
        state != 4'b1000 &&
        u_symbolic_model.depth >= 7'd2 &&
        u_symbolic_model.index_ext ==
            u_symbolic_model.depth - 7'd2
    )
    |-> (s1 == u_symbolic_model.tracked_data)
}

# Second logical stack entry in state D
assert -name lemma_sym_second_q {
    @(posedge clk) disable iff (!reset_n)
    (
        state == 4'b1000 &&
        u_symbolic_model.depth >= 7'd2 &&
        u_symbolic_model.index_ext ==
            u_symbolic_model.depth - 7'd2
    )
    |-> (q == u_symbolic_model.tracked_data)
}

# Third logical stack entry in state A
assert -name lemma_sym_third_reg {
    @(posedge clk) disable iff (!reset_n)
    (
        state == 4'b0001 &&
        u_symbolic_model.depth >= 7'd3 &&
        u_symbolic_model.index_ext ==
            u_symbolic_model.depth - 7'd3
    )
    |-> (s2 == u_symbolic_model.tracked_data)
}

# Third logical stack entry in state C
assert -name lemma_sym_third_q {
    @(posedge clk) disable iff (!reset_n)
    (
        state == 4'b0100 &&
        u_symbolic_model.depth >= 7'd3 &&
        u_symbolic_model.index_ext ==
            u_symbolic_model.depth - 7'd3
    )
    |-> (q == u_symbolic_model.tracked_data)
}

# Pending memory read in states B and D
assert -name lemma_sym_third_q1 {
    @(posedge clk) disable iff (!reset_n)
    (
        (state == 4'b0010 || state == 4'b1000) &&
        u_symbolic_model.depth >= 7'd3 &&
        u_symbolic_model.index_ext ==
            u_symbolic_model.depth - 7'd3
    )
    |-> (umem.q1 == u_symbolic_model.tracked_data)
}

# Logical depth consistency
assert -name lemma_sym_depth {
    @(posedge clk) disable iff (!reset_n)
    u_symbolic_model.depth == u_assumptions.depth
}

# Write pointer consistency
assert -name lemma_sym_spw {
    @(posedge clk) disable iff (!reset_n)
    spw == (u_symbolic_model.depth - 7'd1)
}

# Read pointer consistency
assert -name lemma_sym_spr {
    @(posedge clk) disable iff (!reset_n)
    (u_symbolic_model.depth > 7'd1)
    |-> (spr == spw - 8'd1)
}
