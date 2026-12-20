`timescale 1ns / 1ps

module led_controller(
    input  wire clk,
    input  wire rst,

    // From Alert Generator
    input  wire intrusion_detected,
    input  wire alert_pulse,

    // LEDs
    output reg  green_led,
    output reg  red_led
);

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            green_led <= 1'b1;
            red_led   <= 1'b0;
        end else begin
            if (!intrusion_detected) begin
                green_led <= 1'b1;
                red_led   <= 1'b0;
            end else begin
                green_led <= 1'b0;
                red_led   <= 1'b1;
            end
        end
    end

endmodule