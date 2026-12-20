module tb;
parameter ptr_width = 3;

reg rclk, r_rst, r_en;
reg [ptr_width : 0] g_wptr_sync;
wire [ptr_width : 0] g_rptr ;
wire [ptr_width : 0] b_rptr ;
wire empty;

rptr_handler #(.ptr_width(ptr_width)) DUT (.rclk(rclk),
                .r_en(r_en),
                .r_rst(r_rst),
                .g_wptr_sync(g_wptr_sync),
                .g_rptr(g_rptr),
                .b_rptr(b_rptr),
                .empty(empty));

always #5 rclk = ~rclk;

initial begin 
    rclk = 0;
    r_rst = 0;
    r_en = 0;
    g_wptr_sync = 0;
end

integer  i;

initial begin 
    $monitor("At time : %0t , r_rst = %b, r_en = %b, g_wptr_sync = %b, g_rptr = %b, b_rptr = %b, empty = %b",$time, r_rst, r_en , g_wptr_sync, g_rptr, b_rptr, empty);
    $dumpfile("read_handler.vcd");
    $dumpvars(0,tb);

    @(negedge rclk);
    r_rst = 1;
    r_en  = 1;

    // 1. Stay empty first (g_wptr_sync = 0, r_en = 1)
    // Verify empty stays 1 and b_rptr stays 0000
    g_wptr_sync = 4'b0000;
    repeat(3) @(negedge rclk);

    // 2. Simulate the write side pushing 8 items (converted to Gray code)
    // empty should drop to 0 and rptr should chase wptr
    for (i = 1; i <= 8; i = i + 1) begin
        g_wptr_sync = i ^ (i >> 1);  // Binary to Gray!
        @(negedge rclk);
    end

    // 3. Stop writing (hold g_wptr_sync at Gray(8) = 1100)
    // Let read handler catch up and assert empty = 1 again
    repeat(3) @(negedge rclk);

    $finish;


end
endmodule