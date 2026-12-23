`timescale 1ns/1ps

module tb_datapath;

    logic clk;
    logic rst_n;
    logic cpu_en;
    logic imem_write;
    logic [1:0] imem_wr_addr;
    logic [7:0] imem_wr_data;
    logic readout;
    logic [7:0] result;

    datapath dut (
        .clk(clk),
        .rst_n(rst_n),
        .cpu_en(cpu_en),
        .imem_write(imem_write),
        .imem_wr_addr(imem_wr_addr),
        .imem_wr_data(imem_wr_data),
        .readout(readout),
        .result(result)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    task automatic load_instruction(
        input logic [1:0] addr,
        input logic [7:0] instr
    );
        @(negedge clk);

        imem_wr_addr = addr;
        imem_wr_data = instr;
        imem_write = 1;

        @(negedge clk);
        imem_write = 0;

    endtask

    task automatic run_test(
        input string test_name,
        input logic [7:0] instr0,
        input logic [7:0] instr1,
        input logic [7:0] instr2,
        input logic [7:0] instr3,
        input logic [7:0] exp_r0,
        input logic [7:0] exp_r1,
        input logic [7:0] exp_r2,
        input logic [7:0] exp_r3
    );

        $display("Running: %s", test_name);

        rst_n = 0;
        cpu_en = 0;
        imem_write = 0;
        readout = 0;

        imem_wr_addr = 0;
        imem_wr_data = 0;

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        load_instruction(2'd0, instr0);
        load_instruction(2'd1, instr1);
        load_instruction(2'd2, instr2);
        load_instruction(2'd3, instr3);

        cpu_en = 1;

        repeat (4) @(posedge clk);
        #1;

        cpu_en = 0;
        readout = 1;

        #1;

        assert (dut.register_file.reg_file[0] === exp_r0)
            else $fatal(1, "%s: R0 expected %d, got %d",
                test_name, exp_r0,
                dut.register_file.reg_file[0]);

        assert (dut.register_file.reg_file[1] === exp_r1)
            else $fatal(1, "%s: R1 expected %d, got %d",
                test_name, exp_r1,
                dut.register_file.reg_file[1]);

        assert (dut.register_file.reg_file[2] === exp_r2)
            else $fatal(1, "%s: R2 expected %d, got %d",
                test_name, exp_r2,
                dut.register_file.reg_file[2]);

        assert (dut.register_file.reg_file[3] === exp_r3)
            else $fatal(1, "%s: R3 expected %d, got %d",
                test_name, exp_r3,
                dut.register_file.reg_file[3]);

        $display("PASSED: %s\n", test_name);

    endtask

    initial begin

        // Test 1: Basic arithmetic
        run_test(
            "Basic arithmetic",
            8'b100_00_101,   // LDI R0, 5
            8'b100_01_011,   // LDI R1, 3
            8'b000_00_01_0,  // ADD R0, R1
            8'b001_00_10_1,  // SUBI R0, 2
            8'd6, 8'd3, 8'd0, 8'd0
        );

        // Test 2: Load and store
        run_test(
            "Load and store",
            8'b100_00_111,   // LDI R0, 7
            8'b110_00_101,   // ST R0, 5
            8'b101_10_101,   // LD R2, 5
            8'b000_10_10_1,  // ADDI R2, 2
            8'd7, 8'd0, 8'd9, 8'd0
        );

        assert (dut.data_memory.dmem_reg[5] === 8'd7)
            else $fatal(1, "MEM[5] incorrect");

        // Test 3: Register logical operations
        run_test(
            "Register logic",
            8'b100_00_101,   // LDI R0, 5
            8'b100_01_011,   // LDI R1, 3
            8'b010_00_01_0,  // OR R0, R1
            8'b011_00_01_0,  // XOR R0, R1
            8'd4, 8'd3, 8'd0, 8'd0
        );

        // Test 4: Immediate logical operations
        run_test(
            "Immediate logic",
            8'b100_00_100,   // LDI R0, 4
            8'b010_00_11_1,  // ORI R0, 3
            8'b011_00_10_1,  // XORI R0, 2
            8'b000_00_01_1,  // ADDI R0, 1
            8'd6, 8'd0, 8'd0, 8'd0
        );

        // Test 5: Overflow and underflow
        run_test(
            "Overflow and underflow",
            8'b100_00_000,   // LDI R0, 0
            8'b001_00_01_1,  // SUBI R0, 1
            8'b000_00_01_1,  // ADDI R0, 1
            8'b001_00_10_1,  // SUBI R0, 2
            8'd254, 8'd0, 8'd0, 8'd0
        );

        // Test 6: Register subtraction
        run_test(
            "Register subtraction",
            8'b100_00_111,   // LDI R0, 7
            8'b100_01_011,   // LDI R1, 3
            8'b001_00_01_0,  // SUB R0, R1
            8'b001_00_01_0,  // SUB R0, R1
            8'd1, 8'd3, 8'd0, 8'd0
        );

        // Test 7: Address boundaries
        run_test(
            "Address boundaries",
            8'b100_11_110,   // LDI R3, 6
            8'b110_11_111,   // ST R3, 7
            8'b101_01_111,   // LD R1, 7
            8'b001_01_11_1,  // SUBI R1, 3
            8'd0, 8'd3, 8'd0, 8'd6
        );

        assert (dut.data_memory.dmem_reg[7] === 8'd6)
            else $fatal(1, "MEM[7] incorrect");

        // Test 8: Memory write protection
        run_test(
            "Memory write protection",
            8'b100_00_101,   // LDI R0, 5
            8'b110_00_000,   // ST R0, 0
            8'b000_00_01_1,  // ADDI R0, 1
            8'b000_00_00_1,  // ADDI R0, 0
            8'd6, 8'd0, 8'd0, 8'd0
        );

        assert (dut.data_memory.dmem_reg[0] === 8'd5)
            else $fatal(1, "Unexpected memory write");

        // Test 9: Same source and destination
        run_test(
            "Same register",
            8'b100_10_111,   // LDI R2, 7
            8'b000_10_10_0,  // ADD R2, R2
            8'b010_10_10_0,  // OR R2, R2
            8'b011_10_10_0,  // XOR R2, R2
            8'd0, 8'd0, 8'd0, 8'd0
        );

        // Test 10: AND and ANDI
        run_test(
            "AND and ANDI",
            8'b100_00_111,   // LDI R0, 7
            8'b100_01_110,   // LDI R1, 6
            8'b111_00_01_0,  // AND R0, R1
            8'b111_00_11_1,  // ANDI R0, 3
            8'd2, 8'd6, 8'd0, 8'd0
        );

        $display("ALL 10 TESTS PASSED");
        $finish;

    end

    initial begin
        $dumpfile("cpu.vcd");
        $dumpvars(0, tb_datapath);
    end

endmodule
