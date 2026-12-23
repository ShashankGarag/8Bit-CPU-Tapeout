// eventually, you'll need to append to this some way of writing instruction memory via spi slave; 
// for now, you can use initial begin to load instructions in at the start of execution.
module imem #(
    parameter IMEM_SIZE = 4
)(
    input logic [$clog2(IMEM_SIZE)-1:0] pc,
    output logic [7:0] instruction,

    input logic clk,
    input logic imem_write,
    input logic [$clog2(IMEM_SIZE)-1:0] wr_addr,
    input logic [7:0] wr_data
);

    // 4-deep array of 8-bit instructions
    logic [7:0] imem_reg [0:IMEM_SIZE-1];

    always_ff @(posedge clk) begin
        if (imem_write) begin
            imem_reg[wr_addr] <= wr_data;
        end
    end

    assign instruction = imem_reg[pc];

endmodule