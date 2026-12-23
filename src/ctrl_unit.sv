// generate control signals based on instruction
module ctrl_unit (
    input logic [7:0] insn,
    output logic reg_write,         // write back to rf (0 for branch, store, etc.)
    output logic mem_write,         // write to mem (can remove if you don't have ld/st support)
    output logic mem_to_reg,        // perform load (write to rf from memory)
    output logic [2:0] alu_op,      // ALU operation (e.g. 000 -> add, 001 -> sub, etc.)
    output logic alu_src            // immediate or second source register as ALU input
);

    logic [2:0] opcode;
    assign opcode = insn[7:5];



    always_comb begin

        reg_write = 0;
        mem_write = 0;
        mem_to_reg = 0;
        alu_op = 3'b000;
        alu_src = 0;

        case(opcode)

            3'b000: begin
                reg_write = 1;
                alu_op = 3'b000;
                alu_src = insn[0];
            end

            3'b001: begin
                reg_write = 1;
                alu_op = 3'b001;
                alu_src = insn[0];                
            end

            3'b010: begin
                reg_write = 1;
                alu_op = 3'b010;
                alu_src = insn[0];                
            end

            3'b011: begin
                reg_write = 1;
                alu_op = 3'b011;
                alu_src = insn[0];               
            end

            3'b100: begin
                reg_write = 1;
                alu_op = 3'b100;
                alu_src = 1;
            end

            3'b101: begin
                reg_write = 1;
                mem_to_reg = 1;             
            end

            3'b110: begin
                mem_write = 1;
            end

            3'b111: begin
                reg_write = 1'b1;
                alu_op    = 3'b111;
                alu_src   = insn[0];
            end

            default: begin
            end
        endcase

    end

endmodule