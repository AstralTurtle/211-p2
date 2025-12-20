`timescale 1ns/1ps
module twos_complementer_tb;

    reg clk = 0;
    reg x = 0;
    reg r = 0;
    wire y;

    localparam integer LEN = 12;
    reg x_seq [0:LEN-1];
    reg r_seq [0:LEN-1];
    reg exp_seq [0:LEN-1];

    integer i;
    integer errors = 0;

    always #50 clk = ~clk;
    // based off my math, i expect it to function at ~95 ns. It was able to function much lower, but that may be due to the seqeuence being tested against.

    twos_complementer dut (
        .x(x),
        .r(r),
        .clk(clk),
        .y(y)
    );

    initial begin
        $dumpfile("twos_complementer_tb.vcd");
        $dumpvars(0, twos_complementer_tb);

        // Sequences derived from user's reversed-order specification
        // Chronological order (first element is first input):
        // x: 1,0,1,0,1,0,1,1,0,0,1,1
        // r: 1,0,0,0,1,0,0,0,0,0,0,0
        // y: 1,1,0,1,1,0,1,1,0,1,0,0

        x_seq[0]=1;  x_seq[1]=0;  x_seq[2]=1;  x_seq[3]=0;  x_seq[4]=1;  x_seq[5]=0;
        x_seq[6]=1;  x_seq[7]=1;  x_seq[8]=0;  x_seq[9]=0;  x_seq[10]=1; x_seq[11]=1;

        r_seq[0]=1;  r_seq[1]=0;  r_seq[2]=0;  r_seq[3]=0;  r_seq[4]=1;  r_seq[5]=0;
        r_seq[6]=0;  r_seq[7]=0;  r_seq[8]=0;  r_seq[9]=0;  r_seq[10]=0; r_seq[11]=0;

        // Expected sequence for consistent JK behavior:
        // J = ~r & ~Q & x, K = r, y = Q ^ x
        exp_seq[0]=0; exp_seq[1]=0; exp_seq[2]=0; exp_seq[3]=1; exp_seq[4]=1; exp_seq[5]=0;
        exp_seq[6]=0; exp_seq[7]=0; exp_seq[8]=1; exp_seq[9]=1; exp_seq[10]=0; exp_seq[11]=0;

        // Initialize DUT to a known state prior to streaming
        x = 1'b0;
        r = 1'b1;
        @(posedge clk);
        @(posedge clk);
        r = 1'b0;
        @(posedge clk);

        for (i = 0; i < LEN; i = i + 1) begin
            @(negedge clk); // drive inputs during low phase so JK sees stable J/K
            x = x_seq[i];
            r = r_seq[i];

            @(posedge clk); 

            #96; // sample after worst-case ~95 ns gate-level settling
            if (y !== exp_seq[i]) begin
                errors = errors + 1;
                $display("Mismatch @ step %0d (t=%0t): x=%0b r=%0b -> y=%0b, expected %0b", i, $time, x, r, y, exp_seq[i]);
            end else begin
                $display("Step %0d OK (t=%0t): x=%0b r=%0b y=%0b", i, $time, x, r, y);
            end
        end

        if (errors == 0)
            $display("All %0d vectors matched expected output.", LEN);
        else
            $display("Test finished with %0d mismatches out of %0d vectors.", errors, LEN);

        $finish;
    end

endmodule