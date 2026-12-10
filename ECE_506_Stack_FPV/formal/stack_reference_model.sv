
module stack_reference_model #(
    parameter DW = 16,
    parameter MAX_DEPTH = 64
)(
    input logic clk,
    input logic reset_n,
    input logic [2:0] cmd,
    input logic [DW-1:0] in,
    input logic [DW-1:0] s0
);

    localparam NOP     = 3'b000;
    localparam DROP    = 3'b001;
    localparam DUP     = 3'b010;
    localparam UP      = 3'b100;
    localparam DROP_UP = 3'b101;
    localparam DUP_UP  = 3'b110;

    logic [DW-1:0] ref_mem [0:MAX_DEPTH-1];

    logic [$clog2(MAX_DEPTH+1)-1:0] ref_depth;

    logic [DW-1:0] ref_top;

    assign ref_top = ref_mem[ref_depth-1];

    // Independent abstract stack behavior
    always_ff @(posedge clk or negedge reset_n) begin

        if (!reset_n) begin
            ref_depth  <= 1;
            ref_mem[0] <= '0;
        end

        else begin

            case (cmd)

                NOP: begin
                    // No change
                end

                UP: begin
                    ref_mem[ref_depth-1] <= in;
                end

                DUP: begin
                    if (ref_depth < MAX_DEPTH) begin
                        ref_mem[ref_depth]
                            <= ref_mem[ref_depth-1];

                        ref_depth <= ref_depth + 1'b1;
                    end
                end

                DUP_UP: begin
                    if (ref_depth < MAX_DEPTH) begin
                        ref_mem[ref_depth] <= in;
                        ref_depth <= ref_depth + 1'b1;
                    end
                end

                DROP: begin
                    if (ref_depth > 1)
                        ref_depth <= ref_depth - 1'b1;
                end

                DROP_UP: begin
                    if (ref_depth > 1) begin
                        ref_mem[ref_depth-2] <= in;
                        ref_depth <= ref_depth - 1'b1;
                    end
                end

                default: begin
                    // Unsupported commands excluded
                    // by environmental assumptions
                end

            endcase
        end
    end

    // End-to-end functional correctness
    ast_reference_top:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            s0 == ref_top
        );

    // Logical depth safety
    ast_reference_depth:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            ref_depth inside {[1:MAX_DEPTH]}
        );

    // Individual command correctness
    ast_ref_nop:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            cmd == NOP |=> s0 == ref_top
        );

    ast_ref_up:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            cmd == UP |=> s0 == ref_top
        );

    ast_ref_dup:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            cmd == DUP |=> s0 == ref_top
        );

    ast_ref_drop:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            cmd == DROP |=> s0 == ref_top
        );

    ast_ref_dup_up:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            cmd == DUP_UP |=> s0 == ref_top
        );

    ast_ref_drop_up:
        assert property (
            @(posedge clk)
            disable iff (!reset_n)
            cmd == DROP_UP |=> s0 == ref_top
        );

    // Reachability of logical stack depths
    cov_depth_1:
        cover property (
            @(posedge clk)
            reset_n && ref_depth == 1
        );

    cov_depth_4:
        cover property (
            @(posedge clk)
            reset_n && ref_depth == 4
        );

    cov_depth_16:
        cover property (
            @(posedge clk)
            reset_n && ref_depth == 16
        );

    cov_depth_64:
        cover property (
            @(posedge clk)
            reset_n && ref_depth == MAX_DEPTH
        );

endmodule
