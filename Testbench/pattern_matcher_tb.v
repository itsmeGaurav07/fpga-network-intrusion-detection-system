`timescale 1ns / 1ps

module pattern_matcher_tb;

    localparam ADDR_WIDTH = 11;
    localparam NUM_SIGS   = 8;
    localparam SIG_ADDR_W = 4;
    localparam CLK_PERIOD = 8; // ~125 MHz clock

    // Testbench Inputs
    reg                  clk;
    reg                  rst;
    reg                  packet_ready;
    reg [ADDR_WIDTH-1:0] packet_length;
    reg [7:0]            read_data;
    reg [63:0]           sig_data;
    reg                  comp_match;

    // Testbench Outputs
    wire                  read_en;
    wire [ADDR_WIDTH-1:0] read_addr;
    wire [SIG_ADDR_W-1:0] sig_addr;
    wire                  match_found;
    wire [SIG_ADDR_W-1:0] match_sig_id;
    wire                  scan_done;
    wire [63:0]           window_out;

    // Instantiate DUT
    pattern_matcher #(
        .ADDR_WIDTH(ADDR_WIDTH),
        .NUM_SIGS(NUM_SIGS),
        .SIG_ADDR_W(SIG_ADDR_W)
    ) dut (
        .clk(clk),
        .rst(rst),
        .packet_ready(packet_ready),
        .packet_length(packet_length),
        .read_data(read_data),
        .sig_data(sig_data),
        .comp_match(comp_match),
        .read_en(read_en),
        .read_addr(read_addr),
        .sig_addr(sig_addr),
        .match_found(match_found),
        .match_sig_id(match_sig_id),
        .scan_done(scan_done),
        .window_out(window_out)
    );

    // Clock Gen
    always #(CLK_PERIOD / 2) clk = ~clk;

    // Emulate RAM Read Output (1-cycle delay simulation)
    reg [7:0] dummy_ram [0:15];
    initial begin
        dummy_ram[0]  = 8'h41; // A
        dummy_ram[1]  = 8'h44; // D
        dummy_ram[2]  = 8'h4D; // M
        dummy_ram[3]  = 8'h49; // I
        dummy_ram[4]  = 8'h4E; // N
        dummy_ram[5]  = 8'h20; // ' '
        dummy_ram[6]  = 8'h20; // ' '
        dummy_ram[7]  = 8'h20; // ' '
        dummy_ram[8]  = 8'h0A; // '\n'
    end

    always @(posedge clk) begin
        if (read_en)
            read_data <= dummy_ram[read_addr];
    end

    // Emulate Comparator behavior
    always @(*) begin
        comp_match = (window_out == sig_data) && (sig_data != 64'd0);
    end

    // Emulate Signature Memory Output
    always @(*) begin
        case (sig_addr[2:0])
            3'd2: sig_data = 64'h41_44_4D_49_4E_20_20_20; // "ADMIN   "
            default: sig_data = 64'hFFFF_FFFF_FFFF_FFFF;
        endcase
    end

    initial begin
        clk           = 0;
        rst           = 1;
        packet_ready  = 0;
        packet_length = 0;
        read_data     = 0;

        #(CLK_PERIOD * 5);
        @(negedge clk);
        rst = 0;
        #(CLK_PERIOD * 2);

        @(negedge clk);
        $display("[%0t ns] Triggering Packet Scan...", $time);
        packet_length = 11'd9;
        packet_ready  = 1'b1;
        @(negedge clk);
        packet_ready  = 1'b0;

        // Monitor outputs
        wait(scan_done);
        #(CLK_PERIOD * 2);

        $display("--------------------------------------------------");
        if (match_found)
            $display("[PASS] Pattern Matcher Detected Attack ID: %0d", match_sig_id);
        else
            $display("[FAIL] Pattern Matcher missed signature match.");
        $display("--------------------------------------------------");

        $finish;
    end

endmodule