`timescale 1ns / 1ps

module uart_tx_tb;

    parameter CLK_FREQ  = 125_000_000;
    parameter BAUD_RATE = 115_200;
    localparam CLK_PERIOD = 8;
    localparam BIT_PERIOD = 8680;

    reg        clk;
    reg        rst;
    reg  [7:0] tx_data;
    reg        tx_start;
    wire       baud_tick;
    wire       tx;
    wire       tx_busy;

    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    uart_tx u_dut (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    always #(CLK_PERIOD / 2) clk = ~clk;

    initial begin
        clk      = 1'b0;
        rst      = 1'b1;
        tx_data  = 8'h00;
        tx_start = 1'b0;

        #(CLK_PERIOD * 20);
        rst = 1'b0;
        #(CLK_PERIOD * 50);

        $display("--------------------------------------------------");
        $display("[%0t ns] Starting UART TX Testbench...", $time);
        $display("--------------------------------------------------");

        wait(!tx_busy);
        @(posedge clk);
        tx_data  = 8'h55;
        tx_start = 1'b1;
        @(posedge clk);
        tx_start = 1'b0;

        $display("[%0t ns] Transmitting 0x55...", $time);
        #(BIT_PERIOD * 12);

        wait(!tx_busy);
        @(posedge clk);
        tx_data  = 8'hFF;
        tx_start = 1'b1;
        @(posedge clk);
        tx_start = 1'b0;

        $display("[%0t ns] Transmitting 0xFF...", $time);
        #(BIT_PERIOD * 12);

        $display("--------------------------------------------------");
        $display("[%0t ns] UART TX Simulation Finished.", $time);
        $display("--------------------------------------------------");
        $finish;
    end

endmodule