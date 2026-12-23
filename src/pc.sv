// increment pc every clock cycle, changing which instruction is executed; if you support branch, take that pc instead on branch_taken
module pc #(
    parameter IMEM_SIZE = 4
)(
    input logic clk,
    input logic rst_n,
    input logic cpu_en,

    output logic [$clog2(IMEM_SIZE)-1:0] pc_out
);

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc_out <= 0;
        end
        else if (cpu_en) begin
            pc_out <= pc_out + 1;
        end
    end

endmodule