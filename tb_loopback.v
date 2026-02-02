`timescale 1ns/1ps

module tb_loopback;

    reg clk;
    reg rst;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx_line;
    wire tx_busy;

    wire [7:0] rx_data;
    wire rx_valid;

    // ---------------------------------
    // TX Instance
    // ---------------------------------
    uart_tx tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .data(tx_data),
        .tx(tx_line),
        .busy(tx_busy)
    );

    // ---------------------------------
    // RX Instance
    // ---------------------------------
    uart_rx rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(tx_line),

        .data(rx_data),
        .valid(rx_valid)
    );

    // ---------------------------------
    // Clock (50 MHz)
    // ---------------------------------
    initial clk = 0;
    always #10 clk = ~clk;

    // ---------------------------------
    // Test
    // ---------------------------------
    initial begin

        $dumpfile("dump.vcd");
        $dumpvars(0, tb_loopback);

        // Init
        rst = 1;
        tx_start = 0;
        tx_data = 0;

        #100;
        rst = 0;

        #200;

        // -------- Send A --------
        $display("Sending A...");
        tx_data = 8'h41;
        tx_start = 1;
        #20;
        tx_start = 0;

        wait(rx_valid);
        $display("Received: %h", rx_data);

        #1000;

        // -------- Send B --------
        $display("Sending B...");
        tx_data = 8'h42;
        tx_start = 1;
        #20;
        tx_start = 0;

        wait(rx_valid);
        $display("Received: %h", rx_data);

        #5000;

        $display("Loopback Test Finished");
        $finish;
    end

endmodule