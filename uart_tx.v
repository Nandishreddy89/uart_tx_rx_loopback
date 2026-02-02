`timescale 1ns/1ps

module uart_tx (
    input  wire clk,        // 50 MHz clock
    input  wire rst,        // Active high reset
    input  wire tx_start,   // Start transmission
    input  wire [7:0] data, // Data to transmit
    output reg  tx,         // UART TX line
    output wire busy        // High when transmitting
);

    // ----------------------------------------
    // Parameters
    // ----------------------------------------
    parameter CLK_FREQ  = 50000000;   // 50 MHz
    parameter BAUD_RATE = 9600;

    localparam BAUD_CNT = CLK_FREQ / BAUD_RATE;

    // ----------------------------------------
    // Baud Generator
    // ----------------------------------------
    reg [$clog2(BAUD_CNT)-1:0] baud_cnt;
    reg baud_tick;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            baud_cnt  <= 0;
            baud_tick <= 0;
        end
        else begin
            if (baud_cnt == BAUD_CNT-1) begin
                baud_cnt  <= 0;
                baud_tick <= 1'b1;
            end
            else begin
                baud_cnt  <= baud_cnt + 1'b1;
                baud_tick <= 1'b0;
            end
        end
    end

    // ----------------------------------------
    // State Encoding
    // ----------------------------------------
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // ----------------------------------------
    // Internal Registers
    // ----------------------------------------
    reg [2:0] bit_index;
    reg [7:0] tx_data;
    reg start_latched;

    // ----------------------------------------
    // Busy Flag
    // ----------------------------------------
    assign busy = (state != IDLE);

    // ----------------------------------------
    // Start Latch
    // ----------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst)
            start_latched <= 1'b0;
        else begin
            if (tx_start && state == IDLE)
                start_latched <= 1'b1;
            else if (state == START)
                start_latched <= 1'b0;
        end
    end

    // ----------------------------------------
    // UART TX FSM
    // ----------------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state     <= IDLE;
            tx        <= 1'b1;   // Idle = high
            bit_index <= 3'd0;
            tx_data   <= 8'd0;
        end
        else if (baud_tick) begin

            case (state)

            // -------- IDLE --------
            IDLE: begin
                tx <= 1'b1;

                if (start_latched) begin
                    tx_data <= data;   // Latch data
                    state   <= START;
                end
            end

            // -------- START --------
            START: begin
                tx        <= 1'b0;    // Start bit
                state     <= DATA;
                bit_index <= 3'd0;
            end

            // -------- DATA --------
            DATA: begin
                tx <= tx_data[bit_index];

                if (bit_index == 3'd7)
                    state <= STOP;
                else
                    bit_index <= bit_index + 1'b1;
            end

            // -------- STOP --------
            STOP: begin
                tx    <= 1'b1;        // Stop bit
                state <= IDLE;
            end

            default: state <= IDLE;

            endcase
        end
    end

endmodule