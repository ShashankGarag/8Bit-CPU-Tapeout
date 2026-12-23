// you can remove if you don't plan to support ld/st
module dmem #(
    parameter DMEM_SIZE = 8
)(
    input logic clk,
    input logic rst_n,

    input logic [7:0] st_data,
    input logic [$clog2(DMEM_SIZE)-1:0] st_address,
    input logic mem_write,

    input logic [$clog2(DMEM_SIZE)-1:0] ld_addr,
    output logic [7:0] ld_data
);

    // 8-deep data memory of 8-bit data
    logic [7:0] dmem_reg [0:DMEM_SIZE-1];

    assign ld_data = dmem_reg[ld_addr];

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            for (int i = 0; i < DMEM_SIZE; i++)
                dmem_reg[i] <= 8'b0;
        end
        else begin
            if (mem_write) begin
                dmem_reg[st_address] <= st_data;
            end
        end
    end

endmodule