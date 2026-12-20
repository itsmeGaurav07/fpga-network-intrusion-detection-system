`timescale 1ns / 1ps

module top #(
    parameter CLK_FREQ  = 125_000_000, // 125 MHz system clock on PYNQ-Z2
    parameter BAUD_RATE = 115_200      // Target UART Baud Rate
)(
    input  wire       clk,
    input  wire       rst,
    
    // Physical UART Pins
    input  wire       rx,
    output wire       tx,
    
    // Status & Alert Outputs
    output wire       green_led,
    output wire       red_led,
    output wire       alert_pulse
);

    // Interconnect Signals
    wire        baud_tick;
    wire [7:0]  rx_data;
    wire        rx_valid;
    
    wire        packet_ready;
    wire [10:0] packet_length;
    wire [7:0]  buffer_read_data;
    wire        read_en;
    wire [10:0] read_addr;
    wire        buffer_full;
    
    wire [3:0]  sig_addr;
    wire [63:0] sig_data;
    wire [63:0] current_window;
    wire        comp_match;
    
    wire        match_found;
    wire [3:0]  match_sig_id;
    wire        scan_done;
    
    wire [15:0] total_packets;
    wire [15:0] total_threats;
    
    wire        intrusion_detected;
    wire [2:0]  alert_signature;

    // 1. Baud Rate Generator
    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) u_baud_gen (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick)
    );

    // 2. UART Receiver
    uart_rx u_uart_rx (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .rx(rx),
        .rx_data(rx_data),
        .rx_done(rx_valid)
    );

    // 3. Packet RAM Buffer
    packet_buffer u_packet_buffer (
        .clk(clk),
        .rst(rst),
        .data_in(rx_data),
        .data_valid(rx_valid),
        .packet_consumed(scan_done),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(buffer_read_data),
        .packet_ready(packet_ready),
        .packet_length(packet_length),
        .buffer_full(buffer_full)
    );

    // 4. Attack Signature ROM Memory
    signature_memory u_sig_mem (
        .signature_addr(sig_addr[2:0]),
        .signature_data(sig_data)
    );

    // 5. 64-bit Combinational Comparator
    comparator u_comparator (
        .packet_window(current_window),
        .signature_data(sig_data),
        .match(comp_match)
    );

    // 6. Pattern Matching Search Engine FSM
    pattern_matcher u_pattern_matcher (
        .clk(clk),
        .rst(rst),
        .packet_ready(packet_ready),
        .packet_length(packet_length),
        .read_data(buffer_read_data),
        .sig_data(sig_data),
        .comp_match(comp_match),
        .read_en(read_en),
        .read_addr(read_addr),
        .sig_addr(sig_addr),
        .match_found(match_found),
        .match_sig_id(match_sig_id),
        .scan_done(scan_done),
        .window_out(current_window)
    );

    // 7. Alert Generator Logic
    alert_generator u_alert_gen (
        .clk(clk),
        .rst(rst),
        .attack_detected(match_found),
        .matched_signature(match_sig_id[2:0]),
        .alert_pulse(alert_pulse),
        .intrusion_detected(intrusion_detected),
        .alert_signature(alert_signature)
    );

    // 8. Packet Counter Module
    packet_counter u_packet_counter (
        .clk(clk),
        .rst(rst),
        .scan_done(scan_done),
        .match_found(match_found),
        .total_packets(total_packets),
        .total_threats(total_threats)
    );

    // 9. LED Display Controller
    led_controller u_led_ctrl (
        .clk(clk),
        .rst(rst),
        .intrusion_detected(intrusion_detected),
        .alert_pulse(alert_pulse),
        .green_led(green_led),
        .red_led(red_led)
    );

    // 10. UART Transmitter
    uart_tx u_uart_tx (
        .clk(clk),
        .rst(rst),
        .baud_tick(baud_tick),
        .tx_data({5'b00000, alert_signature}),
        .tx_start(alert_pulse),
        .tx(tx),
        .tx_busy()
    );

endmodule