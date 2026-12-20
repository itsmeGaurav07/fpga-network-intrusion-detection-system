`timescale 1ns / 1ps

module top_tb;

    localparam CLK_FREQ  = 125_000_000; // 125 MHz[cite: 6]
    localparam BAUD_RATE = 115_200;     // 115200 Baud[cite: 6]
    localparam CLK_PERIOD = 8;          // 8ns = 125MHz
    localparam BIT_PERIOD = 8680;       // 1/115200 ? 8.68us = 8680ns

    reg  clk;
    reg  rst;
    reg  rx;
    wire tx;
    wire green_led;
    wire red_led;
    wire alert_pulse;

    // Instantiate Top DUT
    top #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) top_dut (
        .clk(clk),
        .rst(rst),
        .rx(rx),
        .tx(tx),
        .green_led(green_led),
        .red_led(red_led),
        .alert_pulse(alert_pulse)
    );

    // Clock Generation
    always #(CLK_PERIOD / 2) clk = ~clk;

    // Serial UART Byte Injection Task
    task send_uart_byte(input [7:0] byte_in);
        integer i;
        begin
            rx = 1'b0; // Start Bit
            #(BIT_PERIOD);
            
            for (i = 0; i < 8; i = i + 1) begin
                rx = byte_in[i]; // Data Bits LSB first
                #(BIT_PERIOD);
            end
            
            rx = 1'b1; // Stop Bit
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        clk = 0;
        rst = 1;
        rx  = 1'b1; // UART Idle

        #(CLK_PERIOD * 20);
        rst = 0;
        #(CLK_PERIOD * 50);

        $display("--------------------------------------------------");
        $display("[%0t ns] Starting Top-Level NIDS Integration Test", $time);
        $display("--------------------------------------------------");

        // Send Packet: "ROOT    \n" (Matches Signature 3: "ROOT    ")[cite: 4]
        send_uart_byte(8'h52); // R[cite: 4]
        send_uart_byte(8'h4F); // O[cite: 4]
        send_uart_byte(8'h4F); // O[cite: 4]
        send_uart_byte(8'h54); // T[cite: 4]
        send_uart_byte(8'h20); // Space[cite: 4]
        send_uart_byte(8'h20); // Space[cite: 4]
        send_uart_byte(8'h20); // Space[cite: 4]
        send_uart_byte(8'h20); // Space[cite: 4]
        send_uart_byte(8'h0A); // '\n' (Newline packet delimiter)[cite: 2]

        // Wait for pattern matcher processing
        #(BIT_PERIOD * 50);

        $display("--------------------------------------------------");
        $display("[%0t ns] Test Execution Finished.", $time);
        $display("Status - Green LED: %b | Red LED: %b", green_led, red_led);
        $display("--------------------------------------------------");

        $finish;
    end

    // Monitor Alerts
    always @(posedge clk) begin
        if (alert_pulse) begin
            $display("[%0t ns] *** INTRUSION DETECTED ON HARDWARE! *** Alert Pulse Triggered.", $time);
        end
    end

endmodule