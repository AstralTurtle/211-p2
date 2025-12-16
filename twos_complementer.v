`timescale 1ns/1ps

module twos_complementer(input x, r, clk, output y);

    wire Q_out; 
    wire J_in, K_in; 

    // --- 1. Synchronous Logic Implementation ---
    
    // J Input: J = x
    // If x is 1, we want to transition to State 1 (Find 1).
    // If we are already in State 1, J=1 (and K=0) keeps us in State 1.
    // We use a buffer or direct assignment. 
    // (Using a buffer to match your structural style and maintain delay)
    buf #10 U_J_BUF (J_in, x);

    // K Input: K = r
    // We only want to clear the state (go back to 0) if Reset is high.
    // Data (x) should never cause us to leave State 1.
    buf #10 U_K_BUF (K_in, r);

    // --- 2. State Element Instantiation ---
    JK_FF jk_flip_flop (
        .clk(clk), 
        .j(J_in),  
        .k(K_in),  
        .q(Q_out)
    );
    
    // --- 3. Output Logic: y = Q_out XOR x ---
    xor #15 out_gate (y, Q_out, x);

endmodule