`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/06/2026 04:54:16 PM
// Design Name: 
// Module Name: apb_top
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


module apb_top#(
parameter S1_MIN_ADDR = 32'H0,
parameter S1_MAX_ADDR = 32'H7F,
parameter S2_MIN_ADDR = 32'H80,
parameter S2_MAX_ADDR = 32'HFF,
parameter S3_MIN_ADDR = 32'H100,
parameter S3_MAX_ADDR = 32'H3FF,
parameter S4_MIN_ADDR = 32'H400,
parameter S4_MAX_ADDR = 32'H7FF
)

(
    input               pclk,
    input               preset,

    // Input Bus
    input               valid_in,
    input      [31:0]   addr_in,
    input               rw_in,
    input      [31:0]   data_in,
    output              valid_out,
    output     [31:0]   data_out,
    input               more_transfer,
    output     [3:0]    pslverror
);

wire [3:0]  psel;
wire [31:0] pr_data;
wire [31:0] prdata1, prdata2, prdata3, prdata4;

assign pr_data = (psel[0]) ? prdata1 :
                 (psel[1]) ? prdata2 :
                 (psel[2]) ? prdata3 : prdata4;

wire [31:0] padd;
wire [31:0] pwdata;
wire        pwrite;
wire [3:0]  pready;

wire        penable;
wire [3:0]  stm_pslv;

apb_master #(
    .S1_MIN_ADDR (S1_MIN_ADDR),
    .S1_MAX_ADDR (S1_MAX_ADDR),
    .S2_MIN_ADDR (S2_MIN_ADDR),
    .S2_MAX_ADDR (S2_MAX_ADDR),
    .S3_MIN_ADDR (S3_MIN_ADDR),
    .S3_MAX_ADDR (S3_MAX_ADDR),
    .S4_MIN_ADDR (S4_MIN_ADDR),
    .S4_MAX_ADDR (S4_MAX_ADDR)
) m1 (

    // Master Input Bus
    .pclk           (pclk),
    .preset         (preset),
    .valid_in       (valid_in),
    .addr_in        (addr_in),
    .rw_in          (rw_in),
    .data_in        (data_in),
    .valid_out      (valid_out),
    .data_out       (data_out),
    .more_transfer  (more_transfer),

    // Slave Interface
    .prdata         (pr_data),
    .pready         (pready),
    .pwadd          (padd),
    .pwdata         (pwdata),
    .penable        (penable),
    .psel           (psel),
    .pwrite         (pwrite),
    .pslverror_in   (stm_pslv),
    .pslverror_out  (pslverror)
);

apb_slave #(
    .ADDR_MAX (S1_MAX_ADDR),
    .ADDR_MIN (S1_MIN_ADDR)
) s1 (
    .pclk       (pclk),
    .preset     (preset),
    .psel       (psel[0]),
    .pwrite     (pwrite),
    .padd       (padd),
    .pwdata     (pwdata),
    .penable    (penable),
    .prdata     (prdata1),
    .pready     (pready[0]),
    .pslverror  (stm_pslv[0])
);

apb_slave #(
    .ADDR_MAX (S2_MAX_ADDR),
    .ADDR_MIN (S2_MIN_ADDR)
) s2 (
    .pclk       (pclk),
    .preset     (preset),
    .psel       (psel[1]),
    .pwrite     (pwrite),
    .padd       (padd),
    .pwdata     (pwdata),
    .penable    (penable),
    .prdata     (prdata2),
    .pready     (pready[1]),
    .pslverror  (stm_pslv[1])
);

apb_slave #(
    .ADDR_MAX (S3_MAX_ADDR),
    .ADDR_MIN (S3_MIN_ADDR)
) s3 (
    .pclk       (pclk),
    .preset     (preset),
    .psel       (psel[2]),
    .pwrite     (pwrite),
    .padd       (padd),
    .pwdata     (pwdata),
    .penable    (penable),
    .prdata     (prdata3),
    .pready     (pready[2]),
    .pslverror  (stm_pslv[2])
);

apb_slave #(
    .ADDR_MAX (S4_MAX_ADDR),
    .ADDR_MIN (S4_MIN_ADDR)
) s4 (
    .pclk       (pclk),
    .preset     (preset),
    .psel       (psel[3]),
    .pwrite     (pwrite),
    .padd       (padd),
    .pwdata     (pwdata),
    .penable    (penable),
    .prdata     (prdata4),
    .pready     (pready[3]),
    .pslverror  (stm_pslv[3])
);

endmodule
