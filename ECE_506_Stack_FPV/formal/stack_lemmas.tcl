assert -name lemma_write_pointer {
    @(posedge clk) disable iff (!reset_n)
    spw == (u_reference_model.ref_depth - 1)
}

assert -name lemma_read_pointer {
    @(posedge clk) disable iff (!reset_n)
    (u_reference_model.ref_depth > 1)
    |-> (spr == (spw - 8'd1))
}

assert -name lemma_depth_consistency {
    @(posedge clk) disable iff (!reset_n)
    u_reference_model.ref_depth == u_assumptions.depth
}
