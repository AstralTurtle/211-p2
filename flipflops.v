`timescale 1ns/1ps

module D_Latch (input D_in, En, output Q, output Q_n);

    wire S, R;
    wire D_n;

    not #5 U_D_INV (D_n, D_in);

    nand #12 U_S_DRV (S, D_in, En);
    nand #12 U_R_DRV (R, D_n, En);

    nand #12 U_Q (Q, S, Q_n);
    nand #12 U_Q_N (Q_n, R, Q);

endmodule // 29 ns

module D_FF (input D, clk, output Q, output Q_n);

    wire clk_n;
    wire Q_M, Q_M_n;

    not #5 U_CLK_INV (clk_n, clk);

    D_Latch Master_Latch (
        .D_in(D), 
        .En(clk_n), 
        .Q(Q_M), 
        .Q_n(Q_M_n)
    );

    D_Latch Slave_Latch (
        .D_in(Q_M), 
        .En(clk),   
        .Q(Q), 
        .Q_n(Q_n)
    );

endmodule // 34 ns

module JK_FF(clk, j, k, q);

    input clk, j, k;
    output q;

    wire D_in;
    wire q_n;

    wire j_q_n;
    wire k_n_q;
    wire k_n;

    not #5 U_K_INV (k_n, k);

    and #10 U_AND1 (j_q_n, j, q_n);
    and #10 U_AND2 (k_n_q, k_n, q);

    or #10 U_D_OR (D_in, j_q_n, k_n_q);

    D_FF DFF_Core (
        .D(D_in), 
        .clk(clk), 
        .Q(q), 
        .Q_n(q_n)
    );

endmodule // ~ 70 ns