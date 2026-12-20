
`timescale 1ns / 1ps

module pattern_matcher #(
    parameter ADDR_WIDTH = 11,
    parameter NUM_SIGS   = 8,
    parameter SIG_ADDR_W = 4
)(
    input  wire                  clk,
    input  wire                  rst,

    input  wire                  packet_ready,
    input  wire [ADDR_WIDTH-1:0] packet_length,
    input  wire [7:0]            read_data,
    input  wire [63:0]           sig_data,
    input  wire                  comp_match,

    output reg                   read_en,
    output reg  [ADDR_WIDTH-1:0] read_addr,
    output reg  [SIG_ADDR_W-1:0] sig_addr,

    output reg                   match_found,
    output reg  [SIG_ADDR_W-1:0] match_sig_id,
    output reg  [NUM_SIGS-1:0]   match_mask,

    output reg                   scan_done,
    output reg                   busy,

    output wire [63:0]           window_out
);

    localparam IDLE        = 4'd0;
    localparam LOAD_ADDR   = 4'd1;
    localparam LOAD_SHIFT  = 4'd2;
    localparam COMPARE     = 4'd3;
    localparam NEXT_SIG    = 4'd4;
    localparam SLIDE_ADDR  = 4'd5;
    localparam SLIDE_SHIFT = 4'd6;
    localparam DONE        = 4'd7;
    localparam WAIT_RELEASE= 4'd8;

    reg [3:0] state;
    reg [63:0] window;
    reg [2:0] load_counter;

    assign window_out = window;

    always @(posedge clk) begin
        if (rst) begin
            state        <= IDLE;
            read_en      <= 1'b0;
            read_addr    <= 0;
            sig_addr     <= 0;
            match_found  <= 1'b0;
            match_sig_id <= 0;
            match_mask   <= 0;
            scan_done    <= 1'b0;
            busy         <= 1'b0;
            load_counter <= 0;
            window       <= 0;
        end else begin

            scan_done <= 1'b0;

            case (state)

                IDLE: begin
                    read_en      <= 1'b0;
                    busy         <= 1'b0;
                    read_addr    <= 0;
                    sig_addr     <= 0;
                    load_counter <= 0;
                    window       <= 0;

                    if (packet_ready) begin
                        match_found  <= 1'b0;
                        match_sig_id <= 0;
                        match_mask   <= 0;
                        busy         <= 1'b1;

                        if (packet_length < 8) begin
                            state <= DONE;
                        end else begin
                            read_en <= 1'b1;
                            state   <= LOAD_ADDR;
                        end
                    end
                end

                LOAD_ADDR: begin
                    read_addr <= read_addr + 1'b1;
                    state     <= LOAD_SHIFT;
                end

                LOAD_SHIFT: begin
                    window <= {window[55:0], read_data};

                    if (load_counter == 3'd7) begin
                        read_en <= 1'b0;
                        state   <= COMPARE;
                    end else begin
                        load_counter <= load_counter + 1'b1;
                        state        <= LOAD_ADDR;
                    end
                end

                COMPARE: begin
                    read_en <= 1'b0;

                    if (comp_match) begin
                        match_found <= 1'b1;
                        match_sig_id <= sig_addr;
                        match_mask[sig_addr] <= 1'b1;
                        state <= NEXT_SIG;
                    end else if (sig_addr < NUM_SIGS - 1) begin
                        sig_addr <= sig_addr + 1'b1;
                        state <= COMPARE;
                    end else begin
                        sig_addr <= 0;

                        if (read_addr < packet_length) begin
                            read_en <= 1'b1;
                            state <= SLIDE_ADDR;
                        end else begin
                            state <= DONE;
                        end
                    end
                end

                NEXT_SIG: begin
                    if (sig_addr < NUM_SIGS - 1) begin
                        sig_addr <= sig_addr + 1'b1;
                        state <= COMPARE;
                    end else begin
                        sig_addr <= 0;

                        if (read_addr < packet_length) begin
                            read_en <= 1'b1;
                            state <= SLIDE_ADDR;
                        end else begin
                            state <= DONE;
                        end
                    end
                end

                SLIDE_ADDR: begin
                    read_addr <= read_addr + 1'b1;
                    state <= SLIDE_SHIFT;
                end

                SLIDE_SHIFT: begin
                    window <= {window[55:0], read_data};
                    read_en <= 1'b0;
                    state <= COMPARE;
                end

                DONE: begin
                    read_en <= 1'b0;
                    busy <= 1'b0;
                    scan_done <= 1'b1;
                    state <= WAIT_RELEASE;
                end

                WAIT_RELEASE: begin
                    read_en <= 1'b0;

                    if (!packet_ready) begin
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    read_en <= 1'b0;
                    busy <= 1'b0;
                end

            endcase
        end
    end

endmodule
