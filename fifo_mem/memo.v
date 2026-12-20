module memo #(parameter width = 8 , depth = 8, ptr_width = 3 )(
    input wclk, rclk, 
   // input w_rst, r_rst, 
    input w_en, r_en,
    input full, empty,
    input [width-1 : 0] data_in,
    input [ptr_width : 0] b_wptr, b_rptr,
    output reg [width-1 : 0] data_out
    
);

reg [width-1:0] FIFO [depth-1:0];

always @(posedge wclk) begin
    if(w_en & !full) begin
        FIFO[b_wptr[ptr_width-1:0]] <= data_in;
    end
end

always @(posedge rclk) begin
    if (r_en & !empty) begin
        data_out <= FIFO[b_rptr[ptr_width-1:0]];
    end
end

endmodule