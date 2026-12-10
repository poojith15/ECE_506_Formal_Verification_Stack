// Bind environmental assumptions

bind stack2 stack_assumptions #(
    .MAX_DEPTH(64)
) u_assumptions (
    .clk(clk),
    .reset_n(reset_n),
    .cmd(cmd)
);


// Bind baseline assertions

bind stack2 stack_baseline_sva #(
    .AW(AW),
    .DW(DW)
) u_baseline_sva (
    .clk(clk),
    .reset_n(reset_n),
    .cmd(cmd),
    .in(in),

    .s0(s0),
    .s1(s1),
    .s2(s2),
    .q(q),

    .spr(spr),
    .spw(spw),
    .sp(sp),

    .state(state),
    .rden(rden),
    .wren(wren)
);
