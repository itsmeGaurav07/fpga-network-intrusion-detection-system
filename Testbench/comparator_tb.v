`timescale 1ns / 1ps

module comparator_tb;

    // Testbench Signals
    reg  [63:0] packet_window;
    reg  [63:0] signature_data;
    wire        match;

    // Instantiate Design Under Test (DUT)
    comparator dut (
        .packet_window(packet_window),
        .signature_data(signature_data),
        .match(match)
    );

    // Test Procedure
    initial begin
        $display("--------------------------------------------------");
        $display("Starting Comparator Testbench...");
        $display("--------------------------------------------------");

        // Test Case 1: Exact Match
        packet_window  = 64'h53_45_43_55_52_49_54_59; // "SECURITY" ASCII
        signature_data = 64'h53_45_43_55_52_49_54_59; // "SECURITY" ASCII
        #10;
        
        if (match === 1'b1) begin
            $display("[PASS] Test 1: Exact Match Detected! (packet = 0x%h)", packet_window);
        end else begin
            $display("[FAIL] Test 1: Expected Match=1, Got Match=%b", match);
        end

        // Test Case 2: 1-Bit Mismatch
        packet_window  = 64'h53_45_43_55_52_49_54_59; 
        signature_data = 64'h53_45_43_55_52_49_54_58; // Last byte differs ('Y' vs 'X')
        #10;

        if (match === 1'b0) begin
            $display("[PASS] Test 2: Mismatch Correctly Identified! (0x%h != 0x%h)", packet_window, signature_data);
        end else begin
            $display("[FAIL] Test 2: Expected Match=0, Got Match=%b", match);
        end

        // Test Case 3: Completely Different Payloads
        packet_window  = 64'hDEAD_BEEF_CAFE_BABE;
        signature_data = 64'h1234_5678_9ABC_DEF0;
        #10;

        if (match === 1'b0) begin
            $display("[PASS] Test 3: Completely different inputs produce Match=0.");
        end else begin
            $display("[FAIL] Test 3: False positive detected!");
        end

        $display("--------------------------------------------------");
        $display("Comparator Testbench Finished Successfully.");
        $display("--------------------------------------------------");
        $finish;
    end

endmodule