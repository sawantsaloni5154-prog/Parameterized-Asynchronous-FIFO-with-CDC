module tb;
parameter WIDTH = 3 ; 
reg clk;
reg rst;
reg [WIDTH : 0] din;
wire [WIDTH: 0] dout;
wire Q1;

sync_2ff #(.WIDTH(WIDTH)) DUT (.clk(clk),
              .rst(rst),
              .din(din),
              .dout(dout));

always #5 clk = ~clk; //100MHZ freq
initial begin
    clk = 0;
    rst = 0;
    din = 4'b0000;
end

initial begin
    $monitor("At time: %0t, din = %b, dout = %b", $time , din, dout);
    $dumpfile("sync_2ff.vcd");
    $dumpvars(0,tb);

    @(negedge clk); rst = 1; din = 4'b0001;
    @(negedge clk); rst = 1; din = 4'b1011;
    #20;

    $finish;

end
endmodule





