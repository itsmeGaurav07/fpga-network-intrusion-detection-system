
`timescale 1ns / 1ps

module packet_counter (
    input  wire        clk,
    input  wire        rst,

    // Asserted for one clock cycle after scanning
    input  wire        scan_done,

    // All matching signatures from pattern matcher
    input  wire [7:0]  match_mask,

    // Statistics
    output reg  [15:0] total_packets,
    output reg  [15:0] total_threats
);

    always @(posedge clk) begin

        if (rst) begin
            total_packets <= 16'd0;
            total_threats <= 16'd0;
        end

        else if (scan_done) begin

            // Count each completed packet once.
            total_packets <= total_packets + 1'b1;

            // Count a packet as one threat if at least
            // one signature was detected.
            if (|match_mask) begin
                total_threats <= total_threats + 1'b1;
            end

        end

    end

endmodule
