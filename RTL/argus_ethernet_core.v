
`timescale 1ns / 1ps

module argus_ethernet_core #(
    parameter RAM_DEPTH = 2048,
    parameter ADDR_WIDTH = 11
)(
    input  wire clk,
    input  wire rst,

    // =====================================================
    // PACKET INPUT
    // =====================================================

    input  wire [7:0] packet_data,
    input  wire       packet_valid,

    // =====================================================
    // LED AND ALERT OUTPUTS
    // =====================================================

    output wire green_led,
    output wire red_led,
    output wire alert_pulse,

    // =====================================================
    // DETECTION STATUS
    // =====================================================

    output wire       busy,
    output reg        packet_done,
    output wire       attack_detected,
    output wire [7:0] match_mask,

    // =====================================================
    // PACKET STATISTICS
    // =====================================================

    output wire [15:0] total_packets,
    output wire [15:0] total_threats,

    // =====================================================
    // AXI GPIO CHANNEL 2 STATUS
    // =====================================================

    output wire [31:0] status_word,

    // =====================================================
    // SECOND AXI GPIO COUNTER INTERFACE
    // =====================================================

    output wire [31:0] counter_status
);

    // =====================================================
    // INTERNAL SIGNALS
    // =====================================================

    wire packet_ready;
    wire [ADDR_WIDTH-1:0] packet_length;

    wire read_en;
    wire [ADDR_WIDTH-1:0] read_addr;
    wire [7:0] read_data;

    wire buffer_full;

    wire [3:0] sig_addr;
    wire [63:0] sig_data;

    wire [63:0] current_window;
    wire comp_match;

    wire match_found;
    wire [3:0] match_sig_id;

    wire [7:0] matcher_match_mask;
    wire matcher_busy;

    wire scan_done;

    wire intrusion_detected;
    wire [7:0] alert_match_mask;
    wire [2:0] alert_signature;


    // =====================================================
    // 1. PACKET BUFFER
    // =====================================================

    packet_buffer #(
        .RAM_DEPTH(RAM_DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) u_packet_buffer (
        .clk             (clk),
        .rst             (rst),

        .data_in         (packet_data),
        .data_valid      (packet_valid),

        .packet_consumed (scan_done),

        .read_en         (read_en),
        .read_addr       (read_addr),
        .read_data       (read_data),

        .packet_ready    (packet_ready),
        .packet_length   (packet_length),
        .buffer_full     (buffer_full)
    );


    // =====================================================
    // 2. SIGNATURE MEMORY
    // =====================================================

    signature_memory u_signature_memory (
        .signature_addr (sig_addr[2:0]),
        .signature_data (sig_data)
    );


    // =====================================================
    // 3. COMPARATOR
    // =====================================================

    comparator u_comparator (
        .packet_window  (current_window),
        .signature_data (sig_data),
        .match          (comp_match)
    );


    // =====================================================
    // 4. PATTERN MATCHER
    // =====================================================

    pattern_matcher #(
        .ADDR_WIDTH (ADDR_WIDTH),
        .NUM_SIGS   (8),
        .SIG_ADDR_W (4)
    ) u_pattern_matcher (
        .clk            (clk),
        .rst            (rst),

        .packet_ready   (packet_ready),
        .packet_length  (packet_length),

        .read_data      (read_data),
        .sig_data       (sig_data),
        .comp_match     (comp_match),

        .read_en        (read_en),
        .read_addr      (read_addr),
        .sig_addr       (sig_addr),

        .match_found    (match_found),
        .match_sig_id   (match_sig_id),
        .match_mask     (matcher_match_mask),

        .scan_done      (scan_done),
        .busy           (matcher_busy),

        .window_out     (current_window)
    );


    // =====================================================
    // 5. ALERT GENERATOR
    // =====================================================

    alert_generator u_alert_generator (
        .clk                (clk),
        .rst                (rst),

        .scan_done          (scan_done),
        .match_mask         (matcher_match_mask),

        .alert_pulse        (alert_pulse),
        .intrusion_detected (intrusion_detected),
        .alert_match_mask   (alert_match_mask),
        .alert_signature    (alert_signature)
    );


    // =====================================================
    // 6. PACKET COUNTER
    // =====================================================

    packet_counter u_packet_counter (
        .clk           (clk),
        .rst           (rst),

        .scan_done     (scan_done),
        .match_mask    (matcher_match_mask),

        .total_packets (total_packets),
        .total_threats (total_threats)
    );


    // =====================================================
    // 7. LED CONTROLLER
    // =====================================================

    led_controller u_led_controller (
        .clk                (clk),
        .rst                (rst),

        .intrusion_detected (intrusion_detected),

        .green_led          (green_led),
        .red_led            (red_led)
    );


    // =====================================================
    // 8. DETECTION STATUS SIGNALS
    // =====================================================

    assign busy            = matcher_busy;
    assign attack_detected = intrusion_detected;
    assign match_mask      = alert_match_mask;


    // =====================================================
    // 9. PACKET COMPLETION FLAG
    // =====================================================

    // Sticky completion flag.
    // Set after a completed scan.
    // Cleared when the next packet starts arriving.

    always @(posedge clk) begin

        if (rst) begin
            packet_done <= 1'b0;
        end

        else begin

            if (scan_done) begin
                packet_done <= 1'b1;
            end

            else if (packet_valid &&
                     !packet_ready &&
                     !matcher_busy) begin

                packet_done <= 1'b0;

            end

        end

    end


    // =====================================================
    // 10. PACKED DETECTION STATUS
    // =====================================================

    // Bit 0      : busy
    // Bit 1      : packet_done
    // Bit 2      : attack_detected
    // Bits 10:3  : match_mask
    // Bits 31:11 : Reserved

    assign status_word = {
        21'd0,
        match_mask,
        attack_detected,
        packet_done,
        busy
    };


    // =====================================================
    // 11. PACKED COUNTER STATUS
    // =====================================================

    // Bits 15:0  : total_packets
    // Bits 31:16 : total_threats

    assign counter_status = {
        total_threats,
        total_packets
    };


endmodule
