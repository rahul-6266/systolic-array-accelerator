`timescale 1ns/1ps

/* verilator lint_off DECLFILENAME */
module pe_mac #(
    parameter integer DATA_WIDTH = 16,
    parameter integer ACC_WIDTH  = 32
) (
    input  wire                         clk,
    input  wire                         rst_n,
    input  wire                         clear_acc,
    input  wire signed [DATA_WIDTH-1:0] a_in,
    input  wire signed [DATA_WIDTH-1:0] b_in,
    output reg  signed [DATA_WIDTH-1:0] a_out,
    output reg  signed [DATA_WIDTH-1:0] b_out,
    output reg  signed [ACC_WIDTH-1:0]  acc_out
);
    wire signed [2*DATA_WIDTH-1:0] prod = a_in * b_in;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_out <= 0; b_out <= 0; acc_out <= 0;
        end else if (clear_acc) begin
            a_out <= 0; b_out <= 0; acc_out <= 0;
        end else begin
            a_out   <= a_in;
            b_out   <= b_in;
            acc_out <= acc_out + {{(ACC_WIDTH-2*DATA_WIDTH){prod[2*DATA_WIDTH-1]}}, prod};
        end
    end
endmodule
/* verilator lint_on DECLFILENAME */

module systolic_array #(
    parameter integer N          = 4,
    parameter integer DATA_WIDTH = 16,
    parameter integer ACC_WIDTH  = 32
) (
    input  wire                     clk,
    input  wire                     rst_n,
    input  wire                     clear_acc,
    input  wire [N*DATA_WIDTH-1:0]  a_in_vec,
    input  wire [N*DATA_WIDTH-1:0]  b_in_vec,
    output wire [N*N*ACC_WIDTH-1:0] c_out_mat
);
    wire signed [DATA_WIDTH-1:0] a_wire [0:N-1][0:N];
    wire signed [DATA_WIDTH-1:0] b_wire [0:N][0:N-1];
    wire signed [ACC_WIDTH-1:0]  c_wire [0:N-1][0:N-1];

    genvar r, c;
    generate
        for (r = 0; r < N; r = r + 1) begin : g_row_in
            assign a_wire[r][0] = $signed(a_in_vec[r*DATA_WIDTH +: DATA_WIDTH]);
        end
        for (c = 0; c < N; c = c + 1) begin : g_col_in
            assign b_wire[0][c] = $signed(b_in_vec[c*DATA_WIDTH +: DATA_WIDTH]);
        end
        for (r = 0; r < N; r = r + 1) begin : g_pe_r
            for (c = 0; c < N; c = c + 1) begin : g_pe_c
                pe_mac #(.DATA_WIDTH(DATA_WIDTH), .ACC_WIDTH(ACC_WIDTH)) u_pe (
                    .clk(clk), .rst_n(rst_n), .clear_acc(clear_acc),
                    .a_in(a_wire[r][c]), .b_in(b_wire[r][c]),
                    .a_out(a_wire[r][c+1]), .b_out(b_wire[r+1][c]), .acc_out(c_wire[r][c])
                );
                assign c_out_mat[(r*N + c)*ACC_WIDTH +: ACC_WIDTH] = c_wire[r][c];
            end
        end
    endgenerate
endmodule
