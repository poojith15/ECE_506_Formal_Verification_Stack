module stack_symbolic_model #(
    parameter DW = 16,
    parameter MAX_DEPTH = 64
)(
    input logic clk,
    input logic reset_n,
    input logic [2:0] cmd,
    input logic [DW-1:0] in,
    input logic [DW-1:0] s0,
    input logic [5:0] track_index
);

    localparam NOP     = 3'b000;
    localparam DROP    = 3'b001;
    localparam DUP     = 3'b010;
    localparam UP      = 3'b100;
    localparam DROP_UP = 3'b101;
    localparam DUP_UP  = 3'b110;

    logic [6:0] depth;
    logic [6:0] index_ext;
    logic [DW-1:0] tracked_data;

    assign index_ext = {1'b0, track_index};

    // Symbolic index must remain constant.
    asm_stable_index:
        assume property (
            @(posedge clk)
            $stable(track_index)
        );

    // Track logical stack depth independently.
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            depth <= 7'd1;
        else begin
            case (cmd)
                DUP, DUP_UP:
                    depth <= depth + 7'd1;

                DROP, DROP_UP:
                    depth <= depth - 7'd1;

                default: ;
            endcase
        end
    end

    // Track data at an arbitrary logical position.
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n)
            tracked_data <= '0;
        else begin
            case (cmd)

                UP:
                    if (index_ext == depth - 7'd1)
                        tracked_data <= in;

                DUP:
                    if (index_ext == depth)
                        tracked_data <= s0;

                DUP_UP:
                    if (index_ext == depth)
                        tracked_data <= in;

                DROP_UP:
                    if (index_ext == depth - 7'd2)
                        tracked_data <= in;

                default: ;

            endcase
        end
    end

    // Whenever the tracked entry becomes the top,
    // its stored value must match the DUT output.
    ast_symbolic_top:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            index_ext == depth - 7'd1
            |-> s0 == tracked_data
        );

    ast_symbolic_depth:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            depth inside {[1:MAX_DEPTH]}
        );

    cov_symbolic_top:
        cover property (
            @(posedge clk)
            reset_n &&
            index_ext == depth - 7'd1
        );

    cov_symbolic_deep:
        cover property (
            @(posedge clk)
            reset_n &&
            depth == MAX_DEPTH &&
            index_ext == 7'd63
        );

endmodule
