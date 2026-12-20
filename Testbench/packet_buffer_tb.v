`timescale 1ns / 1ps

module packet_buffer_tb;

    // Parameters matching DUT defaults
    parameter RAM_DEPTH  = 2048;
    parameter ADDR_WIDTH = 11;
    localparam CLK_PERIOD = 10; // 100 MHz clock

    // Inputs
    reg                  clk;
    reg                  rst;
    reg  [7:0]           data_in;
    reg                  data_valid;
    reg                  read_en;
    reg  [ADDR_WIDTH-1:0] read_addr;

    // Outputs
    wire [7:0]           read_data;
    wire                 packet_ready;
    wire [ADDR_WIDTH-1:0] packet_length;
    wire                 buffer_full;

    // Instantiate Design Under Test (DUT)
    packet_buffer #(
        .RAM_DEPTH(RAM_DEPTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .packet_consumed(1'b0),
        .read_en(read_en),
        .read_addr(read_addr),
        .read_data(read_data),
        .packet_ready(packet_ready),
        .packet_length(packet_length),
        .buffer_full(buffer_full)
    );

    // Clock Generation (100 MHz)
    always #(CLK_PERIOD / 2) clk = ~clk;

    // Task to write a single byte with valid pulse
    task send_byte(input [7:0] b);
        begin
            @(posedge clk);
            data_in    = b;
            data_valid = 1'b1;
            @(posedge clk);
            data_valid = 1'b0;
        end
    endtask

    // Task to read back a byte at a specific address
    task verify_read(input [ADDR_WIDTH-1:0] addr, input [7:0] expected_data);
        begin
            @(posedge clk);
            read_addr = addr;
            read_en   = 1'b1;
            @(posedge clk); // RAM Has 1 clock cycle latency
            read_en   = 1'b0;
            if (read_data === expected_data) begin
                $display("[PASS] Read Addr %0d: Expected 0x%h, Got 0x%h", addr, expected_data, read_data);
            end else begin
                $display("[FAIL] Read Addr %0d: Expected 0x%h, Got 0x%h", addr, expected_data, read_data);
            end
        end
    endtask

    // Test Sequence
    initial begin
        // Initialize Signals
        clk        = 0;
        rst        = 1;
        data_in    = 8'h00;
        data_valid = 1'b0;
        read_en    = 1'b0;
        read_addr  = 0;

        // Apply Reset
        #(CLK_PERIOD * 5);
        rst = 0;
        #(CLK_PERIOD * 5);

        $display("--------------------------------------------------");
        $display("[%0t ns] Test 1: Ingesting Packet Stream...", $time);
        $display("--------------------------------------------------");

        // Send payload bytes: "GET " followed by delimiter 0x0A ('\n')
        send_byte(8'h47); // 'G' at addr 0
        send_byte(8'h45); // 'E' at addr 1
        send_byte(8'h54); // 'T' at addr 2
        send_byte(8'h20); // ' ' at addr 3
        send_byte(8'h0A); // Delimiter '\n' at addr 4 (Triggers packet_ready)

        #(CLK_PERIOD * 2);

        // Check if packet_ready flag triggered correctly
        if (packet_ready && (packet_length == 5)) begin
            $display("[PASS] Packet Ready Flag asserted! Packet Length: %0d bytes", packet_length);
        end else begin
            $display("[FAIL] Packet Ready failed. packet_ready=%b, length=%0d", packet_ready, packet_length);
        end

        $display("\n--------------------------------------------------");
        $display("[%0t ns] Test 2: Reading RAM Content...", $time);
        $display("--------------------------------------------------");

        // Read and verify stored RAM contents
        verify_read(11'd0, 8'h47);
        verify_read(11'd1, 8'h45);
        verify_read(11'd2, 8'h54);
        verify_read(11'd3, 8'h20);
        verify_read(11'd4, 8'h0A);

        #(CLK_PERIOD * 10);
        $display("\n[%0t ns] Packet Buffer Test completed successfully.", $time);
        $finish;
    end

endmodule