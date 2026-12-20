`timescale 1ns / 1ps

module baud_generator #(
    parameter CLK_FREQ  = 125000000,
    parameter BAUD_RATE = 115200
)(
    input  wire clk,
    input  wire rst,
    output reg  baud_tick
);

    localparam integer BAUD_DIV = CLK_FREQ / BAUD_RATE;

    reg [15:0] baud_counter;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            baud_counter <= 16'd0;
            baud_tick    <= 1'b0;
        end else begin
            if (baud_counter >= BAUD_DIV - 1) begin
                baud_counter <= 16'd0;
                baud_tick    <= 1'b1;
            end else begin
                baud_counter <= baud_counter + 1'b1;
                baud_tick    <= 1'b0;
            end
        end
    end

endmodule