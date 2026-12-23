`timescale 1ns/1ps

module tb_top;

    logic clk;
    logic rst_n;
    logic sclk;
    logic cs_n;
    logic mosi;

    logic miso;
    logic miso_en;

    top_wrapper dut (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .miso(miso),
        .miso_en(miso_en)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    task automatic spi_transfer(
        input logic [7:0] send_byte,
        output logic [7:0] rec_byte
    );

        rec_byte = 0;

        for (int i = 7; i >= 0; i--) begin

            mosi = send_byte[i];

            #100;

            sclk = 1;

            #1;
            rec_byte[i] = miso;

            #99;

            sclk = 0;
        end
    endtask

    task automatic run_program(
        input string test_name,
        input logic [7:0] inst0,
        input logic [7:0] inst1,
        input logic [7:0] inst2,
        input logic [7:0] inst3,
        input logic [7:0] expected_result

    );

        logic [7:0] received_byte;

        $display("Running: %s", test_name);

        cs_n = 0;
        #200;

        spi_transfer(inst0, received_byte);
        spi_transfer(inst1, received_byte);
        spi_transfer(inst2, received_byte);
        spi_transfer(inst3, received_byte);

        #100;
        cs_n = 1;

        #400;

        cs_n = 0;
        #200;

        spi_transfer(8'h00, received_byte);

        #100;
        cs_n = 1;
        #200;

        if (received_byte !== expected_result)
            $fatal(1, "%s: Expected %h, got %h",
                test_name, expected_result, received_byte);

        $display("PASSED: %s", test_name);

    endtask

    initial begin
        rst_n = 0;
        sclk = 0;
        cs_n = 1;
        mosi = 0;

        repeat (2) @(posedge clk);
        @(negedge clk);
        rst_n = 1;

        #200;

        run_program("Addition",
            8'h85, 8'h8B, 8'h02, 8'hC0, 8'h08);

        run_program("Subtraction",
            8'h87, 8'h89, 8'h22, 8'hC0, 8'h06);

        run_program("OR",
            8'h85, 8'h8A, 8'h42, 8'hC0, 8'h07);

        run_program("XOR",
            8'h87, 8'h8B, 8'h62, 8'hC0, 8'h04);

        run_program("AND",
            8'h87, 8'h8A, 8'hE2, 8'hC0, 8'h02);

        run_program("Immediate addition",
            8'h85, 8'h07, 8'hC0, 8'hA8, 8'h08);

        run_program("Load and store",
            8'h85, 8'hC3, 8'hAB, 8'hC8, 8'h05);

        $display("ALL TOP LEVEL TESTS PASSED");
        $finish;

    end

    initial begin
        $dumpfile("top.vcd");
        $dumpvars(0, tb_top);
    end

endmodule