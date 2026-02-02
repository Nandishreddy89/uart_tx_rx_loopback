`timescale 1ns/1ps

module uart_rx (
    input  wire clk,
    input  wire rst,
    input  wire rx,

    output reg  [7:0] data,
    output reg  valid
);

    // ---------------------------------
    // Parameters
    // ---------------------------------
    parameter CLK_FREQ  = 50000000;
    parameter BAUD_RATE = 9600;

    localparam BAUD_CNT  = CLK_FREQ / BAUD_RATE;
    localparam HALF_BAUD = BAUD_CNT / 2;

    // ---------------------------------
    // States
    // ---------------------------------
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // ---------------------------------
    // Internal Registers
    // ---------------------------------
    reg [$clog2(BAUD_CNT)-1:0] sample_cnt;
    reg [2:0] bit_index;
    reg [7:0] rx_shift;

    // ---------------------------------
    // RX FSM
    // ---------------------------------
    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state      <= IDLE;
            sample_cnt <= 0;
            bit_index  <= 0;
            rx_shift   <= 0;
            data       <= 0;
            valid      <= 0;
        end
        else begin

            valid <= 1'b0; // default

            case (state)

            // -------- IDLE --------
            IDLE: begin
                if (rx == 0) begin
                    state <= START;
                    sample_cnt <= 0;
                end
            end

            // -------- START --------
            START: begin
                if (sample_cnt == HALF_BAUD) begin
                    sample_cnt <= 0;
                    state <= DATA;
                    bit_index <= 0;
                end
                else
                    sample_cnt <= sample_cnt + 1;
            end

            // -------- DATA --------
            DATA: begin
                if (sample_cnt == BAUD_CNT-1) begin
                    sample_cnt <= 0;

                    rx_shift[bit_index] <= rx;

                    if (bit_index == 7)
                        state <= STOP;
                    else
                        bit_index <= bit_index + 1;
                end
                else
                    sample_cnt <= sample_cnt + 1;
            end

            // -------- STOP --------
            STOP: begin
                if (sample_cnt == BAUD_CNT-1) begin
                    sample_cnt <= 0;

                    data  <= rx_shift;
                    valid <= 1'b1;

                    state <= IDLE;
                end
                else
                    sample_cnt <= sample_cnt + 1;
            end

            default: state <= IDLE;

            endcase
        end
    end

endmodule