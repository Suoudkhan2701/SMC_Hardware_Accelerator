`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/30/2025 08:58:51 AM
// Design Name: 
// Module Name: smc_axi4lite_wrapper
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


`timescale 1ns/1ps
module smc_axi4lite_wrapper #
(
    parameter ADDR_WIDTH = 6,
    parameter DATA_WIDTH = 32
)
(
    input  wire                   S_AXI_ACLK,
    input  wire                   S_AXI_ARESETN,

    input  wire [ADDR_WIDTH-1:0]  S_AXI_AWADDR,
    input  wire                   S_AXI_AWVALID,
    output reg                    S_AXI_AWREADY,

    input  wire [DATA_WIDTH-1:0]  S_AXI_WDATA,
    input  wire [DATA_WIDTH/8-1:0] S_AXI_WSTRB,
    input  wire                   S_AXI_WVALID,
    output reg                    S_AXI_WREADY,

    output reg [1:0]              S_AXI_BRESP,
    output reg                    S_AXI_BVALID,
    input  wire                   S_AXI_BREADY,

    input  wire [ADDR_WIDTH-1:0]  S_AXI_ARADDR,
    input  wire                   S_AXI_ARVALID,
    output reg                    S_AXI_ARREADY,

    output reg [DATA_WIDTH-1:0]   S_AXI_RDATA,
    output reg [1:0]              S_AXI_RRESP,
    output reg                    S_AXI_RVALID,
    input  wire                   S_AXI_RREADY
);

reg signed [31:0] reg_x_in;
reg signed [31:0] reg_x_ref;
reg signed [31:0] reg_K;
reg signed [31:0] reg_phi;
reg signed [31:0] reg_u_ff;

wire signed [31:0] acc_u_out;
wire               acc_valid;

reg [ADDR_WIDTH-1:0] awaddr_q;
reg                  awaddr_valid;

reg [ADDR_WIDTH-1:0] araddr_q;
reg                  araddr_valid;

smc_controller smc_inst (
    .clk   (S_AXI_ACLK),
    .rst   (~S_AXI_ARESETN),
    .x_in  (reg_x_in),
    .x_ref (reg_x_ref),
    .K     (reg_K),
    .phi   (reg_phi),
    .u_ff  (reg_u_ff),
    .u_out (acc_u_out),
    .valid (acc_valid)
);

always @(posedge S_AXI_ACLK) begin
    if (!S_AXI_ARESETN) begin
        S_AXI_AWREADY <= 1'b0;
        awaddr_q      <= {ADDR_WIDTH{1'b0}};
        awaddr_valid  <= 1'b0;
    end else begin
        if (!awaddr_valid && S_AXI_AWVALID) begin
            S_AXI_AWREADY <= 1'b1;
            awaddr_q      <= S_AXI_AWADDR;
            awaddr_valid  <= 1'b1;
        end else begin
            S_AXI_AWREADY <= 1'b0;
            if (S_AXI_WVALID && S_AXI_WREADY)
                awaddr_valid <= 1'b0;
        end
    end
end

always @(posedge S_AXI_ACLK) begin
    if (!S_AXI_ARESETN) begin
        S_AXI_WREADY <= 1'b0;
        S_AXI_BVALID <= 1'b0;
        S_AXI_BRESP  <= 2'b00; //Okay
    end else begin

        if (awaddr_valid && !S_AXI_WREADY) begin
            S_AXI_WREADY <= 1'b1;
        end else begin
            S_AXI_WREADY <= 1'b0;
        end

        if (S_AXI_WVALID && S_AXI_WREADY) begin
            case (awaddr_q[ADDR_WIDTH-1:2])
                0: reg_x_in  <= S_AXI_WDATA;
                1: reg_x_ref <= S_AXI_WDATA;
                2: reg_K     <= S_AXI_WDATA;
                3: reg_phi   <= S_AXI_WDATA;
                4: reg_u_ff  <= S_AXI_WDATA;
                default: ;
            endcase

            S_AXI_BVALID <= 1'b1;
            S_AXI_BRESP  <= 2'b00;
        end

        if (S_AXI_BVALID && S_AXI_BREADY)
            S_AXI_BVALID <= 1'b0;
    end
end

always @(posedge S_AXI_ACLK) begin
    if (!S_AXI_ARESETN) begin
        S_AXI_ARREADY <= 1'b0;
        araddr_valid  <= 1'b0;
        araddr_q      <= {ADDR_WIDTH{1'b0}};
    end else begin
        if (!araddr_valid && S_AXI_ARVALID) begin
            S_AXI_ARREADY <= 1'b1;
            araddr_q      <= S_AXI_ARADDR;
            araddr_valid  <= 1'b1;
        end else begin
            S_AXI_ARREADY <= 1'b0;
            if (S_AXI_RVALID && S_AXI_RREADY)
                araddr_valid <= 1'b0;
        end
    end
end

always @(posedge S_AXI_ACLK) begin
    if (!S_AXI_ARESETN) begin
        S_AXI_RVALID <= 1'b0;
        S_AXI_RRESP  <= 2'b00;
        S_AXI_RDATA  <= {DATA_WIDTH{1'b0}};
    end else begin
        if (araddr_valid && !S_AXI_RVALID) begin
            case (araddr_q[ADDR_WIDTH-1:2])
                5'h05: S_AXI_RDATA <= acc_u_out;
                5'h06: S_AXI_RDATA <= {31'b0, acc_valid};
                default: begin
                    case (araddr_q[ADDR_WIDTH-1:2])
                        0: S_AXI_RDATA <= reg_x_in;
                        1: S_AXI_RDATA <= reg_x_ref;
                        2: S_AXI_RDATA <= reg_K;
                        3: S_AXI_RDATA <= reg_phi;
                        4: S_AXI_RDATA <= reg_u_ff;
                        default: S_AXI_RDATA <= 32'h00000000;
                    endcase
                end
            endcase

            S_AXI_RRESP  <= 2'b00;
            S_AXI_RVALID <= 1'b1;
        end
        if (S_AXI_RVALID && S_AXI_RREADY)
            S_AXI_RVALID <= 1'b0;
    end
end

endmodule
