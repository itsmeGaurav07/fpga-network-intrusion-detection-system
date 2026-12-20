`timescale 1ns / 1ps

module uart_rx_tb;

    parameter CLK_FREQ  = 125_000_000;
    parameter BAUD_RATE = 115_200;
    localparam CLK_PERIOD = 8;         // 8 ns = 125 MHz
    localparam BIT_PERIOD = 8680;      // 1 / 115200 ? 8.68 us

    reg        clk;
    reg        rst;
    reg        rx;
    wire       baud_tick;
    wire [7:0] rx_data;
    wire       rx_done;

    // Baud Generator Instance
    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // UART RX Instance[cite: 8]
    uart_rx u_dut (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    always #(CLK_PERIOD / 2) clk = ~clk;

    task send_uart_byte(input [7:0] data);
        integer i;
        begin
            rx = 1'b0; // Start bit
            #(BIT_PERIOD);
            
            for (i = 0; i < 8; i = i + 1) begin
                rx = data[i]; // LSB first
                #(BIT_PERIOD);
            end
            
            rx = 1'b1; // Stop bit
            #(BIT_PERIOD);
        end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b1;
        rx  = 1'b1; // Idle state HIGH

        #(CLK_PERIOD * 20);
        rst = 1'b0;
        #(CLK_PERIOD * 50);

        $display("--------------------------------------------------");
        $display("[%0t ns] Starting UART RX Simulation...", $time);
        $display("--------------------------------------------------");

        $display("[%0t ns] Transmitting 0xA5 serially...", $time);
        send_uart_byte(8'hA5);

        #(BIT_PERIOD * 2);

        $display("[%0t ns] Transmitting 0x3C serially...", $time);
        send_uart_byte(8'h3C);

        #(BIT_PERIOD * 5);
        $display("--------------------------------------------------");
        $display("[%0t ns] UART RX Simulation Finished.", $time);
        $display("--------------------------------------------------");
        $finish;
    end

    always @(posedge clk) begin
        if (rx_done) begin
            $display("[%0t ns] SUCCESS: Received Byte = 0x%h", $time, rx_data);
        end
    end

endmodule