
`timescale 1ns / 1ps

module packet_buffer #(
    parameter RAM_DEPTH = 2048,
    parameter ADDR_WIDTH = 11
)(
    input  wire                  clk,
    input  wire                  rst,

    // Packet input interface
    input  wire [7:0]            data_in,
    input  wire                  data_valid,

    // Scan completion feedback
    input  wire                  packet_consumed,

    // Pattern matcher read interface
    input  wire                  read_en,
    input  wire [ADDR_WIDTH-1:0] read_addr,
    output reg  [7:0]            read_data,

    // Packet status
    output reg                   packet_ready,
    output reg  [ADDR_WIDTH-1:0] packet_length,
    output wire                  buffer_full
);

    // =====================================================
    // Packet RAM
    // =====================================================

    reg [7:0] ram [0:RAM_DEPTH-1];

    // Points to the next available RAM location.
    reg [ADDR_WIDTH-1:0] write_addr;

    // The final RAM location is reserved to avoid
    // address overflow with the existing ADDR_WIDTH.
    assign buffer_full = (write_addr >= RAM_DEPTH - 1);

    // =====================================================
    // Packet Buffer Control
    // =====================================================

    always @(posedge clk) begin

        if (rst) begin
            write_addr    <= {ADDR_WIDTH{1'b0}};
            packet_ready  <= 1'b0;
            packet_length <= {ADDR_WIDTH{1'b0}};
            read_data     <= 8'd0;
        end

        else begin

            // ---------------------------------------------
            // Release buffer after pattern matcher finishes
            // ---------------------------------------------

            if (packet_consumed) begin

                packet_ready  <= 1'b0;
                write_addr    <= {ADDR_WIDTH{1'b0}};
                packet_length <= {ADDR_WIDTH{1'b0}};

            end

            // ---------------------------------------------
            // Accept data only when buffer is available
            // ---------------------------------------------

            else if (!packet_ready && !buffer_full && data_valid) begin

                ram[write_addr] <= data_in;

                write_addr <= write_addr + 1'b1;

                // Newline terminates the packet.
                // Also terminate if the maximum usable
                // buffer capacity is reached.

                if ((data_in == 8'h0A) ||
                    (write_addr == RAM_DEPTH - 2)) begin

                    packet_ready  <= 1'b1;
                    packet_length <= write_addr + 1'b1;

                end

            end

            // ---------------------------------------------
            // Synchronous RAM read for pattern matcher
            // ---------------------------------------------

            if (read_en) begin
                read_data <= ram[read_addr];
            end

        end
    end

endmodule
