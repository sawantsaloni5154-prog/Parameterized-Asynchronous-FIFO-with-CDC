module rptr_handler #(parameter ptr_width = 3)(
    input rclk, r_rst, r_en,
    input [ptr_width : 0] g_wptr_sync,
    output reg [ptr_width : 0] g_rptr ,
    output reg [ptr_width : 0] b_rptr,
    output reg empty
);

wire [ptr_width : 0] b_rptr_next;
wire [ptr_width : 0] g_rptr_next;

wire rempty;

assign b_rptr_next = b_rptr + (r_en & !empty);
assign g_rptr_next = b_rptr_next ^ (b_rptr_next >> 1);

always @(posedge rclk or negedge r_rst) begin
    if(!r_rst) begin
        b_rptr <= 0 ;
        g_rptr <= 0 ;
end
    else begin
        b_rptr <= b_rptr_next;
        g_rptr <= g_rptr_next;
    end
end

always @(posedge rclk or negedge r_rst) begin
    if(!r_rst) empty <= 1;
    else empty <= rempty;
end

assign rempty = (g_wptr_sync == g_rptr_next);

endmodule

