`timescale 1ns / 1ps

module signature_memory_tb;

    // Testbench Signals
    reg  [2:0]  signature_addr;
    wire [63:0] signature_data;

    integer i;

    // Instantiate DUT
    signature_memory dut (
        .signature_addr(signature_addr),
        .signature_data(signature_data)
    );

    initial begin
        $display("--------------------------------------------------");
        $display("Starting Signature Memory Testbench...");
        $display("--------------------------------------------------");

        for (i = 0; i < 8; i = i + 1) begin
            signature_addr = i[2:0];
            #10; // Combinational delay
            
            case (i)
                0: $display("[Addr %0d] Expected: 'MALWARE ' | Got: 0x%h", i, signature_data);
                1: $display("[Addr %0d] Expected: 'VIRUS   ' | Got: 0x%h", i, signature_data);
                2: $display("[Addr %0d] Expected: 'ADMIN   ' | Got: 0x%h", i, signature_data);
                3: $display("[Addr %0d] Expected: 'ROOT    ' | Got: 0x%h", i, signature_data);
                4: $display("[Addr %0d] Expected: 'LOGIN   ' | Got: 0x%h", i, signature_data);
                5: $display("[Addr %0d] Expected: 'DROP    ' | Got: 0x%h", i, signature_data);
                6: $display("[Addr %0d] Expected: 'PASS    ' | Got: 0x%h", i, signature_data);
                7: $display("[Addr %0d] Expected: 'ERROR   ' | Got: 0x%h", i, signature_data);
            endcase
        end

        $display("--------------------------------------------------");
        $display("Signature Memory Test Finished Successfully.");
        $display("--------------------------------------------------");
        $finish;
    end

endmodule