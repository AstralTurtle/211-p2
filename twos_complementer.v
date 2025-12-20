`timescale 1ns/1ps

module twos_complementer(input x, r, clk, output y);

    wire Q_out; 
    wire J_in, K_in; 
    wire Q_n;
    wire r_n;

    not #5 U_Q_INV (Q_n, Q_out);
    not #5 U_R_INV (r_n, r);

    // Gate-level combinational equations using single JK_FF:
    // J = ~r & ~Q & x  (arm only when not resetting, state is 0, input is 1)
    // K = r            (synchronous reset to state 0)
    wire j_prep;
    and #10 U_J_AND0 (j_prep, r_n, Q_n);
    and #10 U_J_AND1 (J_in, j_prep, x);
    buf #10 U_K_BUF (K_in, r);

    JK_FF jk_flip_flop (
        .clk(clk), 
        .j(J_in),  
        .k(K_in),  
        .q(Q_out)
    );
    
    xor #15 out_gate (y, Q_out, x);

endmodule // 95 ns