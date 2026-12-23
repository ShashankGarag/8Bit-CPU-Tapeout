module alu (
    // based on your ISA, you may not have 3 bits for op -- ensure you tune the bit values
    input logic [2:0] op,
    input logic [7:0] src_1,
    input logic [7:0] src_2,

    output logic [7:0] dst_val
);

    always_comb begin
        case (op)
            3'b000: dst_val = src_1 + src_2;
            3'b001: dst_val = src_1 - src_2;
            3'b010: dst_val = src_1 | src_2;
            3'b011: dst_val = src_1 ^ src_2;
            3'b100: dst_val = src_2;
            3'b111: dst_val = src_1 & src_2;
            default: dst_val = 8'b0;
        endcase
    end

endmodule