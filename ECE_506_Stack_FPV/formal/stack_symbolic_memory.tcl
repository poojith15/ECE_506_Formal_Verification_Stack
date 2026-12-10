assert -name lemma_sym_memory {
    @(posedge clk) disable iff (!reset_n)

    (
        (
            state == 4'b0001 &&
            u_symbolic_model.depth >= 7'd4 &&
            u_symbolic_model.index_ext <=
                u_symbolic_model.depth - 7'd4
        )
        ||
        (
            (state == 4'b0010 || state == 4'b0100) &&
            u_symbolic_model.depth >= 7'd3 &&
            u_symbolic_model.index_ext <=
                u_symbolic_model.depth - 7'd3
        )
        ||
        (
            state == 4'b1000 &&
            u_symbolic_model.depth >= 7'd2 &&
            u_symbolic_model.index_ext <=
                u_symbolic_model.depth - 7'd2
        )
    )
    |->
    (
        umem.mem[
            {2'b00, u_symbolic_model.track_index} + 8'd2
        ] == u_symbolic_model.tracked_data
    )
}
