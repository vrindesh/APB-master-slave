`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 06/06/2026 04:51:27 PM
// Design Name: 
// Module Name: slave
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


module apb_slave #(
    parameter ADDR_MAX = 32'd32,
    parameter ADDR_MIN = 32'd0
)
(
    // control ports
    input               pclk,
    input               preset,

    // ports from master to slave
    input               psel,
    input               pwrite,
    input      [31:0]   padd,
    input      [31:0]   pwdata,
    input               penable,

    output reg [31:0]   prdata,
    output              pready,
    output              pslverror
);

reg [31:0] memory[ADDR_MAX-1:ADDR_MIN];

localparam IDLE   = 2'b0;
localparam SETUP  = 2'b1;
localparam ACCESS = 2'd2;
localparam WAIT   = 2'd3;

integer i;

reg error;
wire error2;

reg pready_en;

assign error2 = (padd == ADDR_MIN || padd == (ADDR_MIN + 2)) ? 1 : 0;
// making restricted memory locations

assign pready = (pready_en && penable) ? 1 : 0;

assign pslverror = (penable && pready && psel && error) ? 1 : 0;

reg [1:0] ps, ns;

//-----------------------------------------------------
// State Register
//-----------------------------------------------------
always @(posedge pclk or negedge preset)
begin
    if(!preset) begin
        ps <= 1'b0;
        ns <= 1'b0;
    end
    else begin
        ps <= ns;
    end
end

//-----------------------------------------------------
// Next State Logic
//-----------------------------------------------------
always @(*)
begin
    case(ps)

        IDLE: begin
            if(psel) begin
                ns <= SETUP;
            end
            else begin
                ns <= IDLE;
            end
        end

        SETUP: begin
            if(penable && psel) begin
                ns <= ACCESS;
            end
            else begin
                ns <= SETUP;
            end
        end

        ACCESS: begin
            if(penable && psel && pready)
                ns <= WAIT;
            else
                ns <= ACCESS;
        end

        WAIT: begin
            if(penable && psel)
                ns <= ACCESS;
            else if(!psel)
                ns <= IDLE;
            else if(psel)
                ns <= SETUP;
        end

    endcase
end

//-----------------------------------------------------
// Output Logic
//-----------------------------------------------------
always @(posedge pclk or negedge preset)
begin
    if(!preset) begin

        pready_en <= 1'b0;
        prdata    <= 32'b0;
        error     <= 1'b0;

        for(i = ADDR_MIN; i < ADDR_MAX; i = i + 1)
            memory[i] <= 0;

    end
    else begin

        case(ps)

            IDLE: begin
                pready_en <= 1'b0;
                prdata    <= 32'b0;
                error     <= 1'b0;
            end

            SETUP: begin

                if((padd >= ADDR_MIN) &&
                   (padd < ADDR_MAX) &&
                   (!error2))
                    error <= 1'b0;

                else if(error2)
                    error <= 1'b1;

                else
                    error <= 1'b1;

            end

            ACCESS: begin

                if(pwrite) begin
                    memory[padd] <= pwdata;
                    pready_en    <= 1'b1;
                end
                else if(!pwrite) begin
                    prdata       <= memory[padd];
                    pready_en    <= 1'b1;
                end

            end

            WAIT: begin
                pready_en <= 1'b0;
            end

        endcase

    end
end

endmodule
