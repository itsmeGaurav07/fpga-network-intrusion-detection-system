
`timescale 1ns / 1ps

module argus_gpio_bridge (
    input  wire        clk,
    input  wire        rst,

    // 32-bit output from AXI GPIO
    input  wire [31:0] gpio_data,

    // Byte stream for ARGUS
    output reg  [7:0]  packet_data,
    output reg         packet_valid
);

    // Two-stage synchronizer for the software toggle bit
    reg toggle_sync1;
    reg toggle_sync2;

    // Previous synchronized toggle state
    reg toggle_seen;

    always @(posedge clk) begin

        if (rst) begin
            toggle_sync1 <= 1'b0;
            toggle_sync2 <= 1'b0;
            toggle_seen  <= 1'b0;

            packet_data  <= 8'd0;
            packet_valid <= 1'b0;
        end

        else begin

            // Synchronize AXI GPIO toggle signal
            toggle_sync1 <= gpio_data[8];
            toggle_sync2 <= toggle_sync1;

            // Default: no new byte
            packet_valid <= 1'b0;

            // Detect a new toggle
            if (toggle_sync2 != toggle_seen) begin

                // Capture the stable byte
                packet_data <= gpio_data[7:0];

                // Generate one-cycle valid pulse
                packet_valid <= 1'b1;

                // Remember the received toggle
                toggle_seen <= toggle_sync2;

            end

        end

    end

endmodule
