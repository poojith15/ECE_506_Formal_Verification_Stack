for {set i 0} {$i < 16} {incr i} {

    set expr [format {
        @(posedge clk) disable iff (!reset_n)
        s0[%d] == u_reference_model.ref_top[%d]
    } $i $i]

    assert -name lemma_top_bit_$i $expr
}
