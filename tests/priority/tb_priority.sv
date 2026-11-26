module tb_priority;
    logic valid[0:15];
    logic [5:0] pa[0:15];
    logic [1:0] pri[0:15];
    wire [5:0] out_pa;
    wire [1:0] out_pri;
    T9990_SPRITE_PRIORITY_TREE dut(valid,pa,pri,out_pa,out_pri);
    integer count=0;
    bit [7:0] expected;
    initial begin
        // All 65536 visibility combinations, each possible data-bit basis,
        // plus the all-one payload. This proves each selected bit independently.
        for(integer mask=0;mask<65536;mask=mask+1) begin
            for(integer basis=0;basis<129;basis=basis+1) begin
                for(integer i=0;i<16;i=i+1) begin
                    valid[i]=(mask>>i)&1;
                    {pri[i],pa[i]}=(basis==128) ? 8'hff :
                        ((basis/8==i) ? (8'h1 << (basis%8)) : 8'h00);
                end
                expected=8'h40;
                for(integer i=15;i>=0;i=i-1)
                    if(valid[i]) expected={pri[i],pa[i]};
                #1;
                if({out_pri,out_pa}!==expected)
                    $fatal(1,"priority mismatch mask=%h basis=%d actual=%h expected=%h",mask,basis,{out_pri,out_pa},expected);
                count++;
            end
        end
        $display("PASS priority tree: %0d cases",count);
        $finish;
    end
endmodule
