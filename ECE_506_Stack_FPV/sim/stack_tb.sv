`timescale 1ns/1ps
module stack_tb;
  localparam int AW=8, DW=16;
  localparam int MAX_DEPTH=64; // conservative test limit, not proven capacity
  localparam logic [2:0] NOP=0, DROP=1, DUP=2, UP=4, DROP_UP=5, DUP_UP=6;
  logic clk=0, reset_n=0;
  logic [DW-1:0] in=0, s0;
  logic [2:0] cmd=NOP;
  stack2 #(.AW(AW),.DW(DW)) dut (.*);
  always #5 clk=~clk;
  logic [DW-1:0] model[$];
  logic [2:0] legal_cmds[6]='{NOP,DROP,DUP,UP,DROP_UP,DUP_UP};
  int checks=0, errors=0, seed=506, seed_init;
  int unsigned random_dummy;
  logic [2:0] op;
  logic [DW-1:0] data;
  string scenario;

  covergroup stack_cg with function sample(logic [2:0] c, logic [3:0] st, int depth);
    option.per_instance=1;
    command_cp: coverpoint c {
      bins nop={0}; bins drop={1}; bins dup={2};
      bins up={4}; bins drop_up={5}; bins dup_up={6};
      illegal_bins unsupported={3,7};
    }
    state_cp: coverpoint st { bins a={1}; bins b={2}; bins c={4}; bins d={8}; }
    class_cp: coverpoint c { bins hold_op={0,4}; bins pop_op={1,5}; bins push_op={2,6}; }
   depth_cp: coverpoint depth {
    bins shallow_depth = {[1:3]};
    bins mid_depth     = {[4:15]};
    bins deep_depth    = {[16:MAX_DEPTH]};
}
    state_class: cross state_cp,class_cp;
    pairs: coverpoint c { bins legal_pairs[] = (0,1,2,4,5,6 => 0,1,2,4,5,6); }
  endgroup
  stack_cg cov=new;

  task automatic check_top(input string label);
    checks++;
    if (s0 !== model[0]) begin
      errors++;
      $error("%s t=%0t cmd=%b depth=%0d expected=%h actual=%h state=%b spr=%h spw=%h",label,$time,cmd,model.size(),model[0],s0,dut.state,dut.spr,dut.spw);
    end
  endtask

  task automatic reset_stack;
    @(negedge clk); cmd=NOP; in=0; reset_n=0;
    model.delete(); model.push_front('0); // observable reset top; conservative sentinel
    repeat(2) @(posedge clk);
    #1; check_top("RESET");
    @(negedge clk); reset_n=1;
  endtask

  task automatic step(input logic [2:0] c, input logic [DW-1:0] d=0);
    logic [DW-1:0] discarded, old_top;
    @(negedge clk); cmd=c; in=d;
    @(posedge clk);
    cov.sample(c,dut.state,model.size());
    old_top=model[0];
    case(c)
      NOP: ;
      UP: model[0]=d;
      DUP: begin
        if(model.size()>=MAX_DEPTH) $fatal(1,"TB depth limit");
        model.push_front(old_top);
      end
      DUP_UP: begin
        if(model.size()>=MAX_DEPTH) $fatal(1,"TB depth limit");
        model.push_front(d);
      end
      DROP: begin
        if(model.size()<2) $fatal(1,"TB underflow");
        discarded=model.pop_front();
      end
      DROP_UP: begin
        if(model.size()<2) $fatal(1,"TB underflow");
        discarded=model.pop_front(); model[0]=d;
      end
      default: $fatal(1,"Unsupported command");
    endcase
    #1; check_top(scenario);
  endtask

  // step() must drive every consecutive cycle. reset_stack returns on a
  // falling edge; the extra idle cycle after reset is NOP and harmless.
  initial begin
    if ($value$plusargs("SEED=%d",seed)) begin end
    seed_init=seed; random_dummy=$urandom(seed_init);
    scenario="Individual commands"; reset_stack();
    step(NOP); step(UP,16'h1234); step(DUP); step(DUP_UP,16'h5678);
    step(DROP); step(NOP); step(NOP); step(DROP_UP,16'hABCD);
    scenario="Consecutive pushes and pops"; reset_stack();
    for(int i=1;i<=12;i++) step(DUP_UP,DW'(i));
    repeat(12) step(DROP);
    step(NOP); step(NOP);
    scenario="Mixed pipeline commands"; reset_stack();
    for(int i=1;i<=8;i++) step(DUP_UP,DW'(16'h1000+i));
    step(DROP); step(DUP_UP,16'hCAFE); step(DROP); step(DROP);
    step(NOP); step(DUP); step(DROP_UP,16'hBEEF); step(NOP); step(NOP);
    scenario="Repeated address reuse"; reset_stack();
    repeat(260) begin step(DUP_UP,16'h4321); step(DROP); step(NOP); step(NOP); end
    scenario="Reset in B"; reset_stack(); step(DUP_UP,1); step(DROP); reset_stack();
    scenario="Reset in C"; step(DUP_UP,2); step(DROP); step(NOP); reset_stack();
    scenario="Reset in D"; step(DUP_UP,3); step(DUP_UP,4); step(DROP); step(DROP); reset_stack();
    scenario="Random legal commands";
    repeat(2000) begin
      op=legal_cmds[$urandom_range(5,0)]; data=DW'($urandom());
      if(model.size()==1 && (op==DROP || op==DROP_UP)) op=DUP_UP;
      if(model.size()==MAX_DEPTH && (op==DUP || op==DUP_UP)) op=DROP;
      step(op,data);
    end
    $display("SUMMARY seed=%0d checks=%0d errors=%0d functional_coverage=%0.2f%%",seed,checks,errors,cov.get_inst_coverage());
    if(errors==0) $display("TEST PASS"); else $display("TEST FAIL");
    $finish;
  end
endmodule
