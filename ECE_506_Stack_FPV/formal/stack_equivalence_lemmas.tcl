assert -name ast_combined_equivalence {
    @(posedge clk) disable iff (!reset_n)

    (u_symbolic_model.depth ==
     u_reference_model.ref_depth)

    &&

    (s0 == u_reference_model.ref_top)

    &&

    (
        (u_symbolic_model.index_ext <
         u_reference_model.ref_depth)

        ->

        (u_symbolic_model.tracked_data ==
         u_reference_model.ref_mem[
             u_symbolic_model.track_index
         ])
    )
}
