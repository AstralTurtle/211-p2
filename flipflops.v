// File: D_Latch_structural.v
// Simple D Latch (Transparent when Enable is HIGH)

module D_Latch (input D_in, En, output Q, output Q_n);

    wire S, R;
    wire D_n;

    not #5 U_D_INV (D_n, D_in);

    // SR Driver Gates
    nand #12 U_S_DRV (S, D_in, En);
    nand #12 U_R_DRV (R, D_n, En);

    // SR Latch (Output)
    nand #12 U_Q (Q, S, Q_n);
    nand #12 U_Q_N (Q_n, R, Q);

endmodule

// File: D_FF_structural.v
// Edge-Triggered D Flip-Flop built from a Master Latch and a Slave Latch.

module D_FF (input D, clk, output Q, output Q_n);

    wire clk_n;
    wire Q_M, Q_M_n; // Master Latch Outputs

    // 1. Clock Inversion for Master Latch
    not #5 U_CLK_INV (clk_n, clk);

    // 2. Master Latch (Transparent when CLK is LOW)
    D_Latch Master_Latch (
        .D_in(D), 
        .En(clk_n), 
        .Q(Q_M), 
        .Q_n(Q_M_n)
    );

    // 3. Slave Latch (Transparent when CLK is HIGH)
    D_Latch Slave_Latch (
        .D_in(Q_M), // Slave's input is Master's output
        .En(clk),   
        .Q(Q), 
        .Q_n(Q_n)
    );

endmodule

// File: JK_FF_structural.v
// JK Flip-Flop built using D-FF and JK Excitation Logic.

module JK_FF(clk, j, k, q);

    input clk, j, k;
    output q;

    wire D_in; // D = J*~q + ~K*q (JK Excitation Logic)
    wire q_n;  // ~q output

    // --- 1. JK Excitation Logic ---
    wire j_q_n;
    wire k_n_q;
    wire k_n;

    // Get ~K (needed for D logic)
    not #5 U_K_INV (k_n, k);

    // The output Q must be fed back to calculate D_in
    // We get q and q_n from the D_FF output.
    
    // J * ~q
    and #10 U_AND1 (j_q_n, j, q_n);
    // ~K * q
    and #10 U_AND2 (k_n_q, k_n, q);

    // D_in = (J*~q) + (~K*q)
    or #10 U_D_OR (D_in, j_q_n, k_n_q);

    // --- 2. Instantiate the D Flip-Flop ---
    D_FF DFF_Core (
        .D(D_in), 
        .clk(clk), 
        .Q(q), 
        .Q_n(q_n)
    );

endmodule