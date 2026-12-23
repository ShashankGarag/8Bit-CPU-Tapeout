module spi_fsm(
    input logic clk,
    input logic rst_n,
    input logic rx_valid,

    output logic cpu_en,
    output logic imem_wr,
    output logic [1:0] imem_wr_addr,
    output logic readout
);

    typedef enum logic [1:0] { 
        LOAD,
        EXECUTE,
        READOUT
    } state_t;

    state_t state, next_state;

    logic [1:0] load_count;
    logic [1:0] exec_count;

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state <= LOAD;
        end
        else begin
            state <= next_state;
        end
    end

    always_comb begin

        next_state = state;

        case (state)

            LOAD: begin
                if (rx_valid && load_count == 2'd3) begin
                    next_state = EXECUTE;
                end
            end

            EXECUTE: begin
                if (exec_count == 2'd3) begin
                    next_state = READOUT;
                end
            end

            READOUT: begin
                if (rx_valid) begin
                    next_state = LOAD;
                end
            end

            default: next_state = LOAD;
        endcase
    end

    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            load_count <= 0;
            exec_count <= 0;
        end

        else begin
            if (state == LOAD && rx_valid) begin
                load_count <= load_count + 1;
            end
            if (state == EXECUTE) begin
                exec_count <= exec_count + 1;
            end
        end
    end

    assign cpu_en = (state == EXECUTE);

    assign imem_wr = (state == LOAD) && rx_valid;

    assign imem_wr_addr = load_count;

    assign readout = (state == READOUT);



endmodule
