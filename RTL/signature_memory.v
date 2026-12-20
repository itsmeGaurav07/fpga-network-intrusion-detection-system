`timescale 1ns / 1ps

module signature_memory(
    input  wire [2:0] signature_addr,
    output reg  [63:0] signature_data
);

    always @(*) begin
        case(signature_addr)
            3'd0: signature_data = {8'h4D, 8'h41, 8'h4C, 8'h57, 8'h41, 8'h52, 8'h45, 8'h20}; // "MALWARE "
            3'd1: signature_data = {8'h56, 8'h49, 8'h52, 8'h55, 8'h53, 8'h20, 8'h20, 8'h20}; // "VIRUS   "
            3'd2: signature_data = {8'h41, 8'h44, 8'h4D, 8'h49, 8'h4E, 8'h20, 8'h20, 8'h20}; // "ADMIN   "
            3'd3: signature_data = {8'h52, 8'h4F, 8'h4F, 8'h54, 8'h20, 8'h20, 8'h20, 8'h20}; // "ROOT    "
            3'd4: signature_data = {8'h4C, 8'h4F, 8'h47, 8'h49, 8'h4E, 8'h20, 8'h20, 8'h20}; // "LOGIN   "
            3'd5: signature_data = {8'h44, 8'h52, 8'h4F, 8'h50, 8'h20, 8'h20, 8'h20, 8'h20}; // "DROP    "
            3'd6: signature_data = {8'h50, 8'h41, 8'h53, 8'h53, 8'h20, 8'h20, 8'h20, 8'h20}; // "PASS    "
            3'd7: signature_data = {8'h45, 8'h52, 8'h52, 8'h4F, 8'h52, 8'h20, 8'h20, 8'h20}; // "ERROR   "
            default: signature_data = 64'd0;
        endcase
    end

endmodule