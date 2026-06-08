`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/06/2026 04:55:13 PM
// Design Name: 
// Module Name: apb_tb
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

module apb_tb();

reg         pclk;
reg         preset;

// Input Bus
reg         valid_in;
reg [31:0]  addr_in;
reg         rw_in;
reg [31:0]  data_in;
wire        valid_out;
wire [31:0] data_out;
reg         more_transfer;
wire [3:0]  pslverror;

apb_top #(
    .S1_MIN_ADDR (32'h0),
    .S1_MAX_ADDR (32'h7f),
    .S2_MIN_ADDR (32'h80),
    .S2_MAX_ADDR (32'hff),
    .S3_MIN_ADDR (32'h100),
    .S3_MAX_ADDR (32'h3ff),
    .S4_MIN_ADDR (32'h400),
    .S4_MAX_ADDR (32'h7ff)
)
m1
(
    .pclk          (pclk),
    .preset        (preset),

    // Input Bus
    .valid_in      (valid_in),
    .addr_in       (addr_in),
    .rw_in         (rw_in),
    .data_in       (data_in),
    .valid_out     (valid_out),
    .data_out      (data_out),
    .more_transfer (more_transfer),
    .pslverror     (pslverror)
);

initial begin
    $dumpfile("waveform.vcd");      // Name of output file
    $dumpvars();

    //$dumpvars(0,pclk,preset,valid_in,addr_in,rw_in,
    //          data_in,valid_out,data_out,
    //          more_transfer,pslverror);

    //$dumpvars(0, top);
    //$dumpvars;
end

initial forever #5 pclk = ~pclk;

initial begin
    pclk          = 0;
    valid_in      = 0;
    addr_in       = 0;
    rw_in         = 0;
    more_transfer = 0;

    #1 preset = 0;
    #2 preset = 1;

    #3 valid_in = 1;
       addr_in  = 32'd24;
       data_in  = 32'd89;
       rw_in    = 1'b1;
       more_transfer = 1;

    #20 rw_in = 0;

    #1000 $finish;
end

initial begin

    fork
        #80 more_transfer = 0;
        #80 valid_in = 0;
    join

    #110 fork   // 2nd transaction

        valid_in = 1;
        addr_in  = 32'd224;
        data_in  = 32'd209;
        rw_in    = 1'b1;
        more_transfer = 1;

        #20 rw_in = 0;
        #80 more_transfer = 0;
        #80 valid_in = 0;

    join

end

endmodule