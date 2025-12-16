`timescale 1ns/1ps

module twos_complementer(input x, r, clk, output y);

    wire Q_out; 
    wire J_in, K_in; 

    buf #10 U_J_BUF (J_in, x);
    buf #10 U_K_BUF (K_in, r);

    JK_FF jk_flip_flop (
        .clk(clk), 
        .j(J_in),  
        .k(K_in),  
        .q(Q_out)
    );
    
    xor #15 out_gate (y, Q_out, x);

endmodule // 95 ns