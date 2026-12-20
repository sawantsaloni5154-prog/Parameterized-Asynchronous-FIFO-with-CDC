//ASYNCRONOUS FIFO

module async_fifo #(parameter width = 8, depth = 8 )(
    input wclk , rclk,
    input w_en, r_en,
    input w_rst, r_rst,
    input [width-1:0] data_in,
    output [width-1:0] data_out,
    output full, empty
);

localparam ptr_width = $clog2(depth) ;

wire [ptr_width:0] g_wptr_sync , g_rptr_sync;
wire [ptr_width :0] b_wptr , b_rptr;
wire [ptr_width :0] g_wptr , g_rptr;

//write pointer to read clock domain
sync_2ff #(.WIDTH(ptr_width)) DUT1 (.clk(rclk), .rst(r_rst), .din(g_wptr), .dout(g_wptr_sync));

//read pointer to write domain
sync_2ff #(.WIDTH(ptr_width)) DUT2 (.clk(wclk), .rst(w_rst), .din(g_rptr), .dout(g_rptr_sync));

wptr_handler #(.ptr_width(ptr_width)) DUT3 (.wclk(wclk), .w_rst(w_rst), .w_en(w_en), .g_rptr_sync(g_rptr_sync), .g_wptr(g_wptr), .b_wptr(b_wptr), .full(full));
rptr_handler #(.ptr_width(ptr_width)) DUT4 (.rclk(rclk), .r_rst(r_rst), .r_en(r_en), .g_wptr_sync(g_wptr_sync), .g_rptr(g_rptr), .b_rptr(b_rptr), .empty(empty));
memo  #(.width(width), .depth(depth), .ptr_width(ptr_width)) DUT5 (.wclk(wclk), .w_en(w_en), .rclk(rclk), .r_en(r_en), .b_wptr(b_wptr), .b_rptr(b_rptr), .data_in(data_in), .full(full), .empty(empty), .data_out(data_out));

endmodule

