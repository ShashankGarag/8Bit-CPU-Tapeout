module datapath (
    input logic clk,
    input logic rst_n,

    input logic cpu_en,
    input logic imem_write,
    input logic [1:0] imem_wr_addr,
    input logic [7:0] imem_wr_data,
    input logic readout,
    output logic [7:0] result
);

    //Instruction memory signals
    logic [1:0] pc;
    logic [7:0] instruction;
    
    //Register file signals
    logic [1:0] rs1;
    logic [1:0] rs2;
    logic [1:0] dst_reg;
    logic [7:0] wr_data;
    logic [7:0] rs1_val;
    logic [7:0] rs2_val;

    //ALU signals
    logic [7:0] immediate;
    logic [7:0] alu_src_2;
    logic [7:0] alu_res;

    //Control Unit signals
    logic reg_write; 
    logic mem_write; 
    logic mem_to_reg;
    logic [2:0] alu_op;
    logic alu_src;

    //Data memory signals
    logic [2:0] mem_addr;
    logic [7:0] ld_data;
    logic [2:0] ld_addr;

    pc program_counter (
        .clk(clk),
        .rst_n(rst_n),
        .pc_out(pc),
        .cpu_en(cpu_en)
    );

    imem instruction_memory (
        .pc(pc),
        .instruction(instruction),
        .clk(clk),
        .imem_write(imem_write),
        .wr_addr(imem_wr_addr),
        .wr_data(imem_wr_data)
    );

    ctrl_unit control_unit (
        .insn(instruction),
        .reg_write(reg_write),
        .mem_write(mem_write),
        .mem_to_reg(mem_to_reg),
        .alu_op(alu_op),
        .alu_src(alu_src)
    );

    assign rs1 = instruction[4:3];
    assign rs2 = instruction[2:1];
    assign dst_reg = instruction[4:3];

    rf register_file (
        .clk(clk),
        .rst_n(rst_n),
        .rs1(rs1),
        .rs2(rs2),
        .rs1_val(rs1_val),
        .rs2_val(rs2_val),
        .dst_reg(dst_reg),
        .wr_data(wr_data),
        .wr_enable(reg_write && cpu_en)
    );

    assign immediate = (instruction[7:5] == 3'b100) ? {5'b00000, instruction[2:0]} : {6'b000000, instruction[2:1]}; //Needs to be 8 bit for ALU input
    assign alu_src_2 = alu_src ? immediate : rs2_val;

    alu alu_inst (
        .op(alu_op),
        .src_1(rs1_val),
        .src_2(alu_src_2),
        .dst_val(alu_res)
    );

    assign mem_addr = instruction[2:0];
    assign ld_addr = readout ? 3'b000 : mem_addr;

    dmem data_memory (
        .clk(clk),
        .rst_n(rst_n),
        .st_data(rs1_val),
        .st_address(mem_addr),
        .ld_addr(ld_addr),
        .ld_data(ld_data),
        .mem_write(mem_write && cpu_en)
    );

    assign wr_data = mem_to_reg ? ld_data : alu_res;
    assign result = ld_data;


endmodule