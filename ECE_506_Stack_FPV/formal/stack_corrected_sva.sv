module stack_baseline_sva #(
    parameter AW = 8,
    parameter DW = 16
)(
    input logic clk,
    input logic reset_n,
    input logic [2:0] cmd,
    input logic [DW-1:0] in,
    input logic [DW-1:0] s0, s1, s2, q,
    input logic [AW-1:0] spr, spw, sp,
    input logic [3:0] state,
    input logic rden, wren
);

    localparam A = 4'b0001;
    localparam B = 4'b0010;
    localparam C = 4'b0100;
    localparam D = 4'b1000;

    localparam NOP     = 3'b000;
    localparam DROP    = 3'b001;
    localparam DUP     = 3'b010;
    localparam UP      = 3'b100;
    localparam DROP_UP = 3'b101;
    localparam DUP_UP  = 3'b110;

    localparam [AW-1:0] ONE = 1;

    logic push, pop, hold_op;

    assign push = (cmd == DUP || cmd == DUP_UP);
    assign pop  = (cmd == DROP || cmd == DROP_UP);
    assign hold_op = (cmd == NOP || cmd == UP);

    default clocking cb @(posedge clk);
    endclocking

    // ========================================
    // 1. RESET ASSERTIONS (6)
    // ========================================

    ast_reset_state:
        assert property (!reset_n |=> state == A);

    ast_reset_s0:
        assert property (!reset_n |=> s0 == '0);

    ast_reset_s1:
        assert property (!reset_n |=> s1 == '0);

    ast_reset_s2:
        assert property (!reset_n |=> s2 == '0);

    ast_reset_spr:
        assert property (!reset_n |=> spr == '0);

    ast_reset_spw:
        assert property (!reset_n |=> spw == '0);


    // ========================================
    // 2. FSM STATE VALIDITY (1)
    // ========================================

    ast_state_onehot:
        assert property (disable iff (!reset_n)
            $onehot(state));


    // ========================================
    // 3. FSM TRANSITION ASSERTIONS (12)
    // ========================================

    // State A

    ast_A_hold:
        assert property (disable iff (!reset_n)
            state == A && hold_op |=> state == A);

    ast_A_push:
        assert property (disable iff (!reset_n)
            state == A && push |=> state == A);

    ast_A_pop:
        assert property (disable iff (!reset_n)
            state == A && pop |=> state == B);

    // State B

    ast_B_hold:
        assert property (disable iff (!reset_n)
            state == B && hold_op |=> state == C);

    ast_B_push:
        assert property (disable iff (!reset_n)
            state == B && push |=> state == A);

    ast_B_pop:
        assert property (disable iff (!reset_n)
            state == B && pop |=> state == D);

    // State C

    ast_C_hold:
        assert property (disable iff (!reset_n)
            state == C && hold_op |=> state == A);

    ast_C_push:
        assert property (disable iff (!reset_n)
            state == C && push |=> state == A);

    ast_C_pop:
        assert property (disable iff (!reset_n)
            state == C && pop |=> state == D);

    // State D

    ast_D_hold:
        assert property (disable iff (!reset_n)
            state == D && hold_op |=> state == C);

    ast_D_push:
        assert property (disable iff (!reset_n)
            state == D && push |=> state == A);

    ast_D_pop:
        assert property (disable iff (!reset_n)
            state == D && pop |=> state == D);


    // ========================================
    // 4. POINTER ASSERTIONS (6)
    // ========================================

    ast_spr_pop:
        assert property (disable iff (!reset_n)
            pop |=> spr == ($past(spr) - ONE));

    ast_spw_pop:
        assert property (disable iff (!reset_n)
            pop |=> spw == $past(spr));

    ast_spr_push:
        assert property (disable iff (!reset_n)
            push |=> spr == $past(spw));

    ast_spw_push:
        assert property (disable iff (!reset_n)
            push |=> spw == ($past(spw) + ONE));

    ast_spr_hold:
        assert property (disable iff (!reset_n)
            hold_op |=> $stable(spr));

    ast_spw_hold:
        assert property (disable iff (!reset_n)
            hold_op |=> $stable(spw));


    // ========================================
    // 5. TOP REGISTER s0 ASSERTIONS (4)
    // ========================================

    ast_s0_input:
        assert property (disable iff (!reset_n)
            cmd[2] |=> s0 == $past(in));

    ast_s0_drop_normal:
        assert property (disable iff (!reset_n)
            cmd == DROP && state != D
            |=> s0 == $past(s1));

    ast_s0_drop_D:
        assert property (disable iff (!reset_n)
            cmd == DROP && state == D
            |=> s0 == $past(q));

    ast_s0_hold:
        assert property (disable iff (!reset_n)
            cmd inside {NOP, DUP}
            |=> $stable(s0));


    // ========================================
    // 6. REGISTER s1 ASSERTIONS (4)
    // ========================================

    ast_s1_pop:
        assert property (disable iff (!reset_n)
            pop |=> s1 == $past(s2));

    ast_s1_push:
        assert property (disable iff (!reset_n)
            push |=> s1 == $past(s0));

    ast_s1_refill:
        assert property (disable iff (!reset_n)
            state == D && hold_op
            |=> s1 == $past(q));

    ast_s1_hold:
        assert property (disable iff (!reset_n)
            state != D && hold_op
            |=> $stable(s1));


    // ========================================
    // 7. REGISTER s2 ASSERTIONS (3)
    // ========================================

    ast_s2_push:
         assert property (
        disable iff (!reset_n)
        push |=> s2 ==
            ($past(state) == D ? $past(q) : $past(s1))
    );

    ast_s2_refill:
        assert property (disable iff (!reset_n)
            state == C && !push
            |=> s2 == $past(q));

    ast_s2_hold:
        assert property (disable iff (!reset_n)
            state != C && !push
            |=> $stable(s2));


    // ========================================
    // 8. MEMORY CONTROL ASSERTIONS (4)
    // ========================================

    ast_read_enable:
        assert property (disable iff (!reset_n)
            rden == pop);

    ast_write_enable:
        assert property (disable iff (!reset_n)
            wren == (push && state == A));

    ast_read_address:
        assert property (disable iff (!reset_n)
            pop |-> sp == spr);

    ast_write_address:
        assert property (disable iff (!reset_n)
            !pop |-> sp == spw);


    // ========================================
    // 9. COMMAND REACHABILITY (6)
    // ========================================

    cov_nop:
        cover property (reset_n && cmd == NOP);

    cov_drop:
        cover property (reset_n && cmd == DROP);

    cov_dup:
        cover property (reset_n && cmd == DUP);

    cov_up:
        cover property (reset_n && cmd == UP);

    cov_drop_up:
        cover property (reset_n && cmd == DROP_UP);

    cov_dup_up:
        cover property (reset_n && cmd == DUP_UP);


    // ========================================
    // 10. FSM STATE REACHABILITY (4)
    // ========================================

    cov_state_A:
        cover property (reset_n && state == A);

    cov_state_B:
        cover property (reset_n && state == B);

    cov_state_C:
        cover property (reset_n && state == C);

    cov_state_D:
        cover property (reset_n && state == D);


    // ========================================
    // 11. FSM STATE-COMMAND COVERAGE (12)
    // ========================================

    cov_A_hold:
        cover property (reset_n && state == A && hold_op);

    cov_A_push:
        cover property (reset_n && state == A && push);

    cov_A_pop:
        cover property (reset_n && state == A && pop);

    cov_B_hold:
        cover property (reset_n && state == B && hold_op);

    cov_B_push:
        cover property (reset_n && state == B && push);

    cov_B_pop:
        cover property (reset_n && state == B && pop);

    cov_C_hold:
        cover property (reset_n && state == C && hold_op);

    cov_C_push:
        cover property (reset_n && state == C && push);

    cov_C_pop:
        cover property (reset_n && state == C && pop);

    cov_D_hold:
        cover property (reset_n && state == D && hold_op);

    cov_D_push:
        cover property (reset_n && state == D && push);

    cov_D_pop:
        cover property (reset_n && state == D && pop);


    // ========================================
    // 12. CONSECUTIVE OPERATIONS (3)
    // ========================================

    cov_consecutive_push:
        cover property (disable iff (!reset_n)
            push ##1 push ##1 push);

    cov_consecutive_pop:
        cover property (disable iff (!reset_n)
            pop ##1 pop ##1 pop);

    cov_mixed_operations:
        cover property (disable iff (!reset_n)
            push ##1 pop ##1 push ##1 pop);

endmodule
