`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/30/2025 08:56:27 AM
// Design Name: 
// Module Name: smc_controller
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module smc_controller(input  clk,
                      input  rst,
                      input  wire [31:0] x_in,
                      input  wire [31:0] x_ref,
                      input  wire [31:0] K,
                      input  wire [31:0] phi,
                      input  wire [31:0] u_ff,
                      output reg  [31:0] u_out,
                      output reg  valid);

  reg signed [31:0] s, s1, sat;
reg signed [63:0] mult;
reg signed [31:0] mult_scaled;

always @(*) begin
    s  = x_in - x_ref;
    s1 = (s < 0) ? -s : s;

    if (s1 >= phi)
        sat = (s < 0) ? -32'h10000000 : 32'h10000000;
    else
        sat = (s <<< 28) / phi;
        mult = $signed(K) * $signed(sat);
        mult_scaled = mult >>> 28;
end

always @(posedge clk or posedge rst) begin
    if (rst) begin
        u_out <= 0;
        valid <= 0;
    end else begin
        u_out <= -mult_scaled + u_ff;
        valid <= 1'b1;
    end
end

endmodule
