//2 FF SYNCRONIZER 

module sync_2ff #(parameter  WIDTH = 3)(
    input clk, 
    input rst, //active low
    input [WIDTH:0] din,
    output reg [WIDTH:0] dout   
);

reg [WIDTH:0] Q1;

always @(posedge clk or negedge rst) begin
    if(!rst) begin
        Q1 <= 0;
        dout <= 0;
    end
    else begin
        Q1 <= din;
        dout <= Q1;
    end
end
endmodule