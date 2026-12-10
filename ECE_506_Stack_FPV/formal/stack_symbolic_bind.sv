bind stack2 stack_symbolic_model #(
    .DW(DW),
    .MAX_DEPTH(64)
) u_symbolic_model (
    .clk(clk),
    .reset_n(reset_n),
    .cmd(cmd),
    .in(in),
    .s0(s0),
    .track_index()
);
