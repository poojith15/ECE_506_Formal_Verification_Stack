module stack_assumptions #(
    parameter MAX_DEPTH = 64
)(
    input logic       clk,
    input logic       reset_n,
    input logic [2:0] cmd
);

    localparam NOP     = 3'b000;
    localparam DROP    = 3'b001;
    localparam DUP     = 3'b010;
    localparam UP      = 3'b100;
    localparam DROP_UP = 3'b101;
    localparam DUP_UP  = 3'b110;

    logic [6:0] depth;
    logic push, pop;

    assign push = (cmd == DUP || cmd == DUP_UP);
    assign pop  = (cmd == DROP || cmd == DROP_UP);

    // Independent logical stack depth tracker
    always_ff @(posedge clk or negedge reset_n)
        if (!reset_n)
            depth <= 7'd1;
        else if (push)
            depth <= depth + 7'd1;
        else if (pop)
            depth <= depth - 7'd1;

    // Only documented commands are supported
    asm_legal_cmd:
        assume property (@(posedge clk)
            disable iff (!reset_n)
            cmd inside {
                NOP, DROP, DUP,
                UP, DROP_UP, DUP_UP
            });

    // Prevent logical stack underflow
    asm_no_underflow:
        assume property (@(posedge clk)
            disable iff (!reset_n)
            pop |-> depth > 1);

    // Prevent exceeding the selected depth limit
    asm_no_overflow:
        assume property (@(posedge clk)
            disable iff (!reset_n)
            push |-> depth < MAX_DEPTH);

endmodule
