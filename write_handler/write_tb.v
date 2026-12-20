module tb;
parameter ptr_width = 3;

reg wclk, w_rst, w_en;
reg [ptr_width : 0] g_rptr_sync;
wire [ptr_width : 0] g_wptr ;
wire [ptr_width : 0] b_wptr ;
wire full;

wptr_handler #(.ptr_width(ptr_width)) DUT (.wclk(wclk),
                .w_en(w_en),
                .w_rst(w_rst),
                .g_rptr_sync(g_rptr_sync),
                .g_wptr(g_wptr),
                .b_wptr(b_wptr),
                .full(full));

always #5 wclk = ~wclk;

initial begin 
    wclk = 0;
    w_rst = 0;
    w_en = 0;
    g_rptr_sync = 0;
end

initial begin 
    $monitor("At time : %0t , w_rst = %b, w_en = %b, g_rptr_sync = %b, g_wptr = %b, b_wptr = %b, full = %b",$time, w_rst, w_en , g_rptr_sync, g_wptr, b_wptr, full);
    $dumpfile("write_handler.vcd");
    $dumpvars(0,tb);

    @(negedge wclk);
    w_rst = 1;
    w_en  = 1;
    g_rptr_sync = 4'b0000;

//check full condin
    repeat(10) @(negedge wclk);

//read once and check full condin    
    g_rptr_sync = 4'b0001;
    repeat(3) @(negedge wclk);

    $finish;

end
endmodule