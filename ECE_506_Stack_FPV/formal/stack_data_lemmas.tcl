# Second logical element in states A, B and C
assert -name lemma_second_register {
    @(posedge clk) disable iff (!reset_n)
    ((state != 4'b1000) &&
     (u_reference_model.ref_depth >= 7'd2))
    |->
    (s1 == u_reference_model.ref_mem[
        u_reference_model.ref_depth - 7'd2])
}

# Second logical element in state D
assert -name lemma_second_memory {
    @(posedge clk) disable iff (!reset_n)
    ((state == 4'b1000) &&
     (u_reference_model.ref_depth >= 7'd2))
    |->
    (q == u_reference_model.ref_mem[
        u_reference_model.ref_depth - 7'd2])
}

# Third logical element in state A
assert -name lemma_third_register {
    @(posedge clk) disable iff (!reset_n)
    ((state == 4'b0001) &&
     (u_reference_model.ref_depth >= 7'd3))
    |->
    (s2 == u_reference_model.ref_mem[
        u_reference_model.ref_depth - 7'd3])
}

# Third logical element in state C
assert -name lemma_third_memory {
    @(posedge clk) disable iff (!reset_n)
    ((state == 4'b0100) &&
     (u_reference_model.ref_depth >= 7'd3))
    |->
    (q == u_reference_model.ref_mem[
        u_reference_model.ref_depth - 7'd3])
}
