`timescale 1ns/1ps

module tb_spi_slave;

    logic clk;
    logic rst_n;

    logic sclk;
    logic cs_n;
    logic mosi;
    logic miso;
    logic miso_enable;

    logic [7:0] tx_byte;
    logic [7:0] rx_byte;
    logic rx_valid;

    spi_slave dut (
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .miso(miso),
        .miso_enable(miso_enable),
        .tx_byte(tx_byte),
        .rx_byte(rx_byte),
        .rx_valid(rx_valid)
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

    int rx_count;
    logic [7:0] prev_rx_byte;

    always @(posedge clk) begin
        if (!rst_n) begin
            rx_count <= 0;
            prev_rx_byte <= 0;
        end
        else if (rx_valid) begin
            rx_count <= rx_count + 1;
            prev_rx_byte <= rx_byte;

            $display("SPI slave received: %h", rx_byte);
        end
    end

    logic [7:0] received_byte;

    initial begin

        rst_n = 0;
        sclk = 0;
        cs_n = 1;
        mosi = 0;
        tx_byte = 0;

        repeat(2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;

        tx_byte = 8'hD2;

        #200;

        cs_n = 0;

        #200;

        assert (miso_enable === 1'b1)
            else $fatal(1, "MISO not enabled");

        spi_transfer(8'h96, received_byte);

        #100;
        cs_n = 1;
        #200;

        assert (prev_rx_byte === 8'h96)
            else $fatal(1, "SPI reception failed");

        assert (received_byte === 8'hD2)
            else $fatal(1, "SPI transmission failed");

        assert (rx_count == 1)
            else $fatal(1, "Incorrect rx_valid count");

        assert (miso_enable === 1'b0)
            else $fatal(1, "MISO not disabled");

        $display("SPI FULL-DUPLEX TEST PASSED");
        $finish;
    end

    initial begin
        $dumpfile("spi.vcd");
        $dumpvars(0, tb_spi_slave);
    end


endmodule