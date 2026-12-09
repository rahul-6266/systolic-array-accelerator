`timescale 1ns/1ps

module systolic_tb;
    localparam integer N = 4, DATA_WIDTH = 16, ACC_WIDTH = 32;

    reg                      clk = 0, rst_n = 0, clear_acc = 0;
    reg  [N*DATA_WIDTH-1:0]  a_in_vec = 0, b_in_vec = 0;
    wire [N*N*ACC_WIDTH-1:0] c_out_mat;

    always #5 clk = ~clk;
    initial begin #200000; $display("FAIL [TIMEOUT]"); $fatal(1); end

    systolic_array #(.N(N), .DATA_WIDTH(DATA_WIDTH), .ACC_WIDTH(ACC_WIDTH)) dut (
        .clk(clk), .rst_n(rst_n), .clear_acc(clear_acc),
        .a_in_vec(a_in_vec), .b_in_vec(b_in_vec), .c_out_mat(c_out_mat)
    );

    reg signed [15:0] mat_a [0:N-1][0:N-1], mat_b [0:N-1][0:N-1];
    reg signed [31:0] mat_c_exp [0:N-1][0:N-1];
    integer r, c, k, t;

    task run_matmul_and_check;
        reg signed [31:0] got_val;
        begin
            for (r = 0; r < N; r = r + 1)
                for (c = 0; c < N; c = c + 1) begin
                    mat_c_exp[r][c] = 32'sd0;
                    for (k = 0; k < N; k = k + 1)
                        mat_c_exp[r][c] = mat_c_exp[r][c] + ($signed(mat_a[r][k]) * $signed(mat_b[k][c]));
                end

            @(negedge clk); clear_acc = 1; a_in_vec = 0; b_in_vec = 0;
            @(posedge clk); @(negedge clk); clear_acc = 0;

            for (t = 0; t < 3*N; t = t + 1) begin
                @(negedge clk);
                for (r = 0; r < N; r = r + 1)
                    a_in_vec[r*16 +: 16] = ((t >= r) && (t - r < N)) ? mat_a[r][t - r] : 16'sd0;
                for (c = 0; c < N; c = c + 1)
                    b_in_vec[c*16 +: 16] = ((t >= c) && (t - c < N)) ? mat_b[t - c][c] : 16'sd0;
                @(posedge clk);
            end

            #1;
            for (r = 0; r < N; r = r + 1)
                for (c = 0; c < N; c = c + 1) begin
                    got_val = $signed(c_out_mat[(r*N + c)*32 +: 32]);
                    if (got_val !== mat_c_exp[r][c]) begin
                        $display("FAIL C[%0d][%0d]: got=%0d exp=%0d", r, c, got_val, mat_c_exp[r][c]);
                        $fatal(1);
                    end
                end
        end
    endtask

    integer test_iter, seed = 32'h2027_4444;
    initial begin
        $dumpfile("systolic_tb.vcd"); $dumpvars(0, systolic_tb);
        rst_n = 0; repeat (3) @(posedge clk); @(negedge clk); rst_n = 1;

        for (r = 0; r < N; r = r + 1)
            for (c = 0; c < N; c = c + 1) begin
                mat_a[r][c] = (r == c) ? 16'sd2 : -16'sd1;
                mat_b[r][c] = $signed(r * 4 + c + 1);
            end
        run_matmul_and_check();

        for (test_iter = 0; test_iter < 10; test_iter = test_iter + 1) begin
            for (r = 0; r < N; r = r + 1)
                for (c = 0; c < N; c = c + 1) begin
                    seed = seed * 32'h41C6_4E6D + 32'h3039;
                    mat_a[r][c] = $signed({{8{seed[7]}}, seed[7:0]});
                    seed = seed * 32'h41C6_4E6D + 32'h3039;
                    mat_b[r][c] = $signed({{8{seed[15]}}, seed[15:8]});
                end
            run_matmul_and_check();
        end

        $display("ALL SYSTOLIC ARRAY TESTS PASSED (11 signed 4x4 matmuls verified)");
        $finish;
    end
endmodule
