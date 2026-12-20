
`timescale 1ns / 1ps

module alert_generator(
    input  wire       clk,
    input  wire       rst,

    // Packet scan completion
    input  wire       scan_done,

    // All signatures detected by pattern matcher
    input  wire [7:0] match_mask,

    // Alert outputs
    output reg        alert_pulse,
    output reg        intrusion_detected,
    output reg [7:0]  alert_match_mask,
    output reg [2:0]  alert_signature
);

    integer i;
    reg signature_found;

    // Retain the first matching signature ID for
    // compatibility with the existing alert output.
    always @(*) begin
        signature_found = 1'b0;
        i = 0;
        alert_signature = 3'd0;

        for (i = 0; i < 8; i = i + 1) begin
            if (match_mask[i] && !signature_found) begin
                alert_signature = i;
                signature_found = 1'b1;
            end
        end
    end

    // Update alert status once per completed packet.
    always @(posedge clk) begin
        if (rst) begin
            alert_pulse       <= 1'b0;
            intrusion_detected <= 1'b0;
            alert_match_mask  <= 8'd0;
        end else begin
            alert_pulse <= 1'b0;

            if (scan_done) begin
                alert_match_mask <= match_mask;
                intrusion_detected <= |match_mask;

                // One-cycle alert pulse for packets
                // containing at least one signature.
                alert_pulse <= |match_mask;
            end
        end
    end

endmodule
