`timescale 1ns/1ps
module async_fifo_tb ;
parameter width = 8, depth = 8 ;

reg  wclk ;
reg rclk ;
reg w_en, r_en;
reg w_rst, r_rst;
reg [width-1:0] data_in;
wire [width-1:0] data_out;
wire full, empty;

async_fifo #(.width(width), .depth(depth)) UUT(
    .wclk(wclk),
    .rclk(rclk),
    .w_rst(w_rst),
    .r_rst(r_rst),
    .w_en(w_en),
    .r_en(r_en),
    .data_in(data_in),
    .data_out(data_out),
    .full(full),
    .empty(empty)
);

integer i, j;

initial wclk = 0;
always #5 wclk = ~wclk;   //wclk = 10ns period = 100mhz

initial rclk = 0;
always #13 rclk = ~rclk;   //rclk = 26ns period = ~38.5mhz 

//creating reusable tasks

task write_data (input [width-1:0] val) ;
    begin
        @(negedge wclk);
        w_en = 1;
        data_in = val;
        @(negedge wclk);
        w_en = 0;
    end
endtask
    

task read_data ;
    begin
        @(negedge rclk);
        r_en = 1;
        @(negedge rclk);
        r_en = 0;
    end
endtask


initial begin 
    $monitor("AT time : %0t, w_en = %b, r_en = %b, data_in = %h, data_out = %h, full = %b, empty = %b", $time, w_en, r_en, data_in, data_out, full, empty);
    $dumpfile("async_fifo.vcd");
    $dumpvars(0,async_fifo_tb);

    //reset both domain

    w_rst = 0; r_rst = 0;
    w_en = 0; r_en = 0;
    data_in = 0;

    repeat(3) @(negedge wclk);

    w_rst = 1;
    r_rst = 1;

    repeat(2) @(negedge rclk);

    //case 1 : fill to full + overflow : write 10 times, 2 more than depth
    for(i=0; i<10; i=i+1) begin
        write_data(8'h10+i);
    end

    //wait for wptr to reach read domain
    repeat(3) @(negedge rclk);

    //case 2: drain to empty + underflow : read 10 times
    for(i=0; i<10; i=i+1) begin
        read_data();
    end

    //wait for rptr to reach write domain
    repeat(3) @(negedge wclk);

    //case 3: concurrent writing and redeaing

    fork
        begin
            for(i=0; i<8; i=i+1) begin
            write_data(8'hA0+i);
            end
        end

        begin
            //wait for atleat 2 writings in data then we will read
            repeat(2) @(negedge rclk);
            wait(!empty);
            for(j=0; j<8; j=j+1) begin
            read_data();
            end
        end
    join

    #50;
    $finish;

end

endmodule

