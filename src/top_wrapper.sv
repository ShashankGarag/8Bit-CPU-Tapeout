module top_wrapper(
    input logic clk,
    input logic rst_n,

    input logic sclk,
    input logic cs_n,
    input logic mosi,

    output logic miso,
    output logic miso_en
);

    logic [7:0] rx_byte;
    logic rx_valid;
    logic [7:0] tx_byte;

    logic cpu_en;
    logic imem_wr;
    logic [1:0] imem_wr_addr;
    logic readout;

    logic [7:0] result;

    spi_slave spi(
        .clk(clk),
        .rst_n(rst_n),
        .sclk(sclk),
        .cs_n(cs_n),
        .mosi(mosi),
        .tx_byte(tx_byte),
        .miso(miso),
        .miso_enable(miso_en),
        .rx_byte(rx_byte),
        .rx_valid(rx_valid)
    );

    spi_fsm fsm(
        .clk(clk),
        .rst_n(rst_n),
        .rx_valid(rx_valid),
        .cpu_en(cpu_en),
        .imem_wr(imem_wr),
        .imem_wr_addr(imem_wr_addr),
        .readout(readout)
    );

    datapath cpu(
        .clk(clk),
        .rst_n(rst_n),
        .cpu_en(cpu_en),
        .imem_write(imem_wr),
        .imem_wr_addr(imem_wr_addr),
        .imem_wr_data(rx_byte),
        .readout(readout),
        .result(result)
    );

    assign tx_byte = readout ? result : 8'b00000000;


endmodule
