`timescale 1ns / 1ps

module brent_kung_adder_generic_tb;
    parameter N = 64;
    // Signals to connect to the UUT
    reg  [N-1:0] A;
    reg  [N-1:0] B;
    reg          Cin;
    wire [N-1:0] Sum;
    wire         Cout;

    // Internal variables for the testbench logic
    reg  [N:0] expected_sum; // N+1 bits to capture the carry-out
    integer i;
    integer errors;

    // Instantiate the Brent-Kung Adder
    brent_kung_adder_generic #(
        .N(N)
    ) uut (
        .A(A),
        .B(B),
        .Cin(Cin),
        .Sum(Sum),
        .Cout(Cout)
    );

    // Test Stimulus
    initial begin
        // Initialize
        A = 0;
        B = 0;
        Cin = 0;
        errors = 0;

        $display("========================================");
        $display("Starting Brent-Kung Adder Tests (N = %0d)", N);
        $display("========================================");

        #100;

        // DIRECTED TESTS (Edge Cases)
        $display("Running Directed Edge Cases...");
        
        // Test 1: All Zeros
        A = 0; B = 0; Cin = 0;
        #10; check_result();

        // Test 2: All Ones (Max Value) without Carry In
        A = {N{1'b1}}; B = {N{1'b1}}; Cin = 0;
        #10; check_result();

        // Test 3: All Ones with Carry In (Forces ripple through whole tree)
        A = {N{1'b1}}; B = {N{1'b1}}; Cin = 1;
        #10; check_result();

        // Test 4: Alternating Checkerboard Pattern
        A = {N/2{2'b10}}; // e.g., 101010...
        B = {N/2{2'b01}}; // e.g., 010101...
        Cin = 0;
        #10; check_result();

        // Test 5: Single bit addition forcing a deep carry
        A = 1; B = {N{1'b1}}; Cin = 0;
        #10; check_result();

        // --- RANDOMIZED TESTS ---
        $display("Running 1000 Randomized Tests...");
        
        for (i = 0; i < 1000; i = i + 1) begin
            // $urandom generates a 32-bit random number. 
            A = $urandom;
            B = $urandom;
            Cin = $urandom_range(0, 1); // Randomly 0 or 1
            #10;
            check_result();
        end

        // Final Report
        $display("========================================");
        if (errors == 0) begin
            $display("SUCCESS: All tests passed!");
        end else begin
            $display("FAILED: %0d errors were detected.", errors);
        end
        $display("========================================");
        
        $finish; // End simulation
    end

    // Self-Checking Task
    task check_result;
        begin
            expected_sum = A + B + Cin;
            
            // Concatenate {Cout, Sum} to compare against the N+1 bit expected result
            if ({Cout, Sum} !== expected_sum) begin
                $display("[ERROR] Time=%0t | A=%h, B=%h, Cin=%b", $time, A, B, Cin);
                $display("        Expected: Cout=%b, Sum=%h", expected_sum[N], expected_sum[N-1:0]);
                $display("        Got     : Cout=%b, Sum=%h", Cout, Sum);
                errors = errors + 1;
            end
        end
    endtask

endmodule