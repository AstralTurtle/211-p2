`timescale 1ns/1ps
module twos_complementer_tb;

    // Testbench signals
    reg clk = 0;
    reg x = 0;
    reg r = 0;
    wire y;

    // Stimulus sequences (length 12)
    localparam integer LEN = 12;
    reg x_seq [0:LEN-1];
    reg r_seq [0:LEN-1];
    reg exp_seq [0:LEN-1];

    integer i;
    integer errors = 0;

    // Clock generation: 100 MHz (10 ns period)
    always #50.00001 clk = ~clk;

    // Device under test
    twos_complementer dut (
        .x(x),
        .r(r),
        .clk(clk),
        .y(y)
    );

    initial begin
        // Optional waveform dump
        $dumpfile("twos_complementer_tb.vcd");
        $dumpvars(0, twos_complementer_tb);

        // Professor-provided sequences
        x_seq[0]=1;  x_seq[1]=0;  x_seq[2]=1;  x_seq[3]=0;  x_seq[4]=1;  x_seq[5]=1;
        x_seq[6]=0;  x_seq[7]=1;  x_seq[8]=0;  x_seq[9]=0;  x_seq[10]=1; x_seq[11]=1;

        r_seq[0]=1;  r_seq[1]=0;  r_seq[2]=0;  r_seq[3]=0;  r_seq[4]=1;  r_seq[5]=0;
        r_seq[6]=0;  r_seq[7]=0;  r_seq[8]=0;  r_seq[9]=0;  r_seq[10]=0; r_seq[11]=0;

        exp_seq[0]=1; exp_seq[1]=1; exp_seq[2]=0; exp_seq[3]=1; exp_seq[4]=0; exp_seq[5]=1;
        exp_seq[6]=1; exp_seq[7]=0; exp_seq[8]=1; exp_seq[9]=1; exp_seq[10]=0; exp_seq[11]=0;

        // Global reset to initialize DUT
        x = 0;
        r = 1'b0; // Start with Reset Low
        @(posedge clk);
        @(posedge clk);
        r = 1'b1; // Pulse reset high to ensure known state if needed
        @(posedge clk);
        r = 1'b0; 
        #1;
        $display("Reset deasserted at t=%0t", $time);

        // Apply vectors one per rising clock edge
        for (i = 0; i < LEN; i = i + 1) begin
            x = x_seq[i];
            r = r_seq[i];
            
            // Setup data before clock edge
            @(posedge clk); 
            
            #1; // allow propagation after clock edge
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