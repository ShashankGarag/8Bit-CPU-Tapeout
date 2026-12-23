`timescale 1ns/1ps

module tb_spi_fsm;

    logic clk;
    logic rst_n;
    logic rx_valid;

    logic cpu_en;
    logic imem_write;
    logic [1:0] imem_wr_addr;
    logic readout;

    spi_fsm dut(
        .clk(clk),
        .rst_n(rst_n),
        .rx_valid(rx_valid),
        .cpu_en(cpu_en),
        .imem_wr(imem_write),
        .imem_wr_addr(imem_wr_addr),
        .readout(readout)
    );

    initial clk = 0;
    always #10 clk = ~clk;

    task automatic receive_instr(
        input logic [1:0] exp_addr
    );
        @(negedge clk);
        rx_valid = 1;

        #1;

        assert (imem_write === 1'b1)
            else $fatal(1, "IMEM write not enabled");

        assert (imem_wr_addr === exp_addr)
            else $fatal(1, "Incorrect write address");

        assert (cpu_en === 1'b0)
            else $fatal(1, "CPU executing during LOAD");

        @(negedge clk);
        rx_valid = 0;

        #1;

    endtask

    initial begin

        rst_n = 0;
        rx_valid = 0;

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;
        #1;

        assert (cpu_en === 1'b0)
        else $fatal(1, "CPU enabled after reset");

        assert (imem_write === 1'b0)
            else $fatal(1, "Unexpected memory write");

        assert (imem_wr_addr === 2'd0)
            else $fatal(1, "Incorrect initial address");

        assert (readout === 1'b0)
            else $fatal(1, "Readout enabled after reset");

        repeat (10) @(posedge clk);
        #1;

        assert (imem_wr_addr === 2'd0)
            else $fatal(1, "Load counter incremented without rx_valid");

        receive_instr(0);
        receive_instr(1);
        receive_instr(2);
        receive_instr(3);

        $display("LOAD TEST PASSED");

        assert (cpu_en === 1'b1)
            else $fatal(1, "Failed to enter EXECUTE");

        assert (imem_write === 1'b0)
            else $fatal(1, "IMEM write enabled during EXECUTE");

        for (int i = 0; i < 4; i++) begin

            @(posedge clk);

            assert (cpu_en === 1'b1)
                else $fatal(1, "CPU stopped executing too early");

            assert (imem_write === 1'b0)
                else $fatal(1, "Unexpected IMEM write");

            #1;

        end

        assert (cpu_en === 1'b0)
            else $fatal(1, "CPU executed too many instructions");

        assert (readout === 1'b1)
            else $fatal(1, "Failed to enter READOUT");

        $display("EXECUTE TEST PASSED");

        repeat (10) @(posedge clk);
        #1;

        assert (readout === 1'b1)
            else $fatal(1, "Premature exit from READOUT");

        assert (cpu_en === 1'b0)
            else $fatal(1, "CPU executing during READOUT");

        @(negedge clk);
        rx_valid = 1;

        @(negedge clk);
        rx_valid = 0;

        #1;

        assert (readout === 1'b0)
            else $fatal(1, "Failed to exit READOUT");

        assert (cpu_en === 1'b0)
            else $fatal(1, "Unexpected CPU execution");

        assert (imem_wr_addr === 2'd0)
            else $fatal(1, "Load counter did not restart");

        assert (imem_write === 1'b0)
            else $fatal(1, "Unexpected memory write");

        $display("READOUT TEST PASSED");

        $display("ALL FSM TESTS PASSED");
        $finish;
    end


    initial begin
        $dumpfile("fsm.vcd");
        $dumpvars(0, tb_spi_fsm);
    end


endmodule