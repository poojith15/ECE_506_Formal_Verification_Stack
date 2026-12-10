assert -name ast_combined_invariant {
    @(posedge clk) disable iff (!reset_n)

    // Top entry
    (
        (u_symbolic_model.index_ext ==
         u_symbolic_model.depth - 7'd1)
        -> (s0 == u_symbolic_model.tracked_data)
    )

    &&

    // Second entry in A, B and C
    (
        (state != 4'b1000 &&
         u_symbolic_model.depth >= 7'd2 &&
         u_symbolic_model.index_ext ==
         u_symbolic_model.depth - 7'd2)
        -> (s1 == u_symbolic_model.tracked_data)
    )

    &&

    // Second entry in D
    (
        (state == 4'b1000 &&
         u_symbolic_model.depth >= 7'd2 &&
         u_symbolic_model.index_ext ==
         u_symbolic_model.depth - 7'd2)
        -> (q == u_symbolic_model.tracked_data)
    )

    &&

    // Third entry in A
    (
        (state == 4'b0001 &&
         u_symbolic_model.depth >= 7'd3 &&
         u_symbolic_model.index_ext ==
         u_symbolic_model.depth - 7'd3)
        -> (s2 == u_symbolic_model.tracked_data)
    )

    &&

    // Third entry in C
    (
        (state == 4'b0100 &&
         u_symbolic_model.depth >= 7'd3 &&
         u_symbolic_model.index_ext ==
         u_symbolic_model.depth - 7'd3)
        -> (q == u_symbolic_model.tracked_data)
    )

    &&

    // Pending memory read in B and D
    (
        ((state == 4'b0010 || state == 4'b1000) &&
         u_symbolic_model.depth >= 7'd3 &&
         u_symbolic_model.index_ext ==
         u_symbolic_model.depth - 7'd3)
        -> (umem.q1 == u_symbolic_model.tracked_data)
    )

    &&

    // Physical memory mapping
    (
        (
            (state == 4'b0001 &&
             u_symbolic_model.depth >= 7'd4 &&
             u_symbolic_model.index_ext <=
             u_symbolic_model.depth - 7'd4)

            ||

            ((state == 4'b0010 || state == 4'b0100) &&
             u_symbolic_model.depth >= 7'd3 &&
             u_symbolic_model.index_ext <=
             u_symbolic_model.depth - 7'd3)

            ||

            (state == 4'b1000 &&
             u_symbolic_model.depth >= 7'd2 &&
             u_symbolic_model.index_ext <=
             u_symbolic_model.depth - 7'd2)
        )
        ->
        (
            umem.mem[
                {2'b00,u_symbolic_model.track_index}
                + 8'd2
            ] == u_symbolic_model.tracked_data
        )
    )
}
