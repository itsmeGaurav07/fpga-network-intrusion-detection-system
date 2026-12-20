`timescale 1ns / 1ps

module comparator(
    input  wire [63:0] packet_window,
    input  wire [63:0] signature_data,
    output wire        match
);

    assign match = (packet_window == signature_data);

endmodule