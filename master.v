`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 03/16/2026 08:06:10 PM
// Design Name: 
// Module Name: master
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


module apb_master #(
    parameter S1_MIN_ADDR = 32'h0,
    parameter S1_MAX_ADDR = 32'h7F,
    parameter S2_MIN_ADDR = 32'h80,
    parameter S2_MAX_ADDR = 32'hFF,
    parameter S3_MIN_ADDR = 32'h100,
    parameter S3_MAX_ADDR = 32'h3FF,
    parameter S4_MIN_ADDR = 32'h400,
    parameter S4_MAX_ADDR = 32'h7FF
)
(
    input               pclk,
    input               preset,

    // Master Input Bus
    input               valid_in,
    input      [31:0]   addr_in,
    input               rw_in,
    input      [31:0]   data_in,
    output reg          valid_out,
    output reg [31:0]   data_out,
    input               more_transfer,
    output      [3:0]   pslverror_out,

    // Master Output APB Bus
    input      [31:0]   prdata,
    input      [3:0]    pready,
    output reg [31:0]   pwadd,
    output reg [31:0]   pwdata,
    output              penable,
    output reg          psel,
    output reg          pwrite,
    input      [3:0]    pslverror_in
);

reg [1:0] ps, ns;

localparam IDLE   = 2'd0;
localparam SETUP  = 2'd1;
localparam ACCESS = 2'd2;

reg penable_en;
reg bus_update;   // signals tell the master to update bus in setup phase during retransfer

assign pslverror_out = pslverror_in;

assign penable = (penable_en) ? 1'b1 : 1'b0;

//------------------------------------------------------
// State Register
//------------------------------------------------------
always @(posedge pclk or negedge preset)
begin
    if(!preset) begin
        ps <= 0;
        ns <= 0;
    end
    else begin
        ps <= ns;
    end
end

//------------------------------------------------------
// Next State Logic
//------------------------------------------------------
always @(*)
begin
    case(ps)

        IDLE: begin
            if(psel)
                ns <= SETUP;
            else
                ns <= IDLE;
        end

        SETUP: begin
            if(psel && penable)
                ns <= ACCESS;
            else if(psel)
                ns <= SETUP;
            else
                ns <= IDLE;
        end

        ACCESS: begin
            if(psel && penable && pready && more_transfer)
                ns <= SETUP;
            else if(psel && penable && pready && (!more_transfer))
                ns <= IDLE;
            else
                ns <= ACCESS;
        end

        default: ns <= IDLE;

    endcase
end

//------------------------------------------------------
// Output Logic
//------------------------------------------------------
always @(posedge pclk or negedge preset)
begin
    if(!preset) begin

        psel        <= 4'b0;
        pwadd       <= 32'b0;
        pwdata      <= 32'b0;

        penable_en  <= 1'b0;

        valid_out   <= 1'b0;
        bus_update  <= 1'b0;

    end
    else begin

        case(ps)

        //--------------------------------------------------
        // IDLE
        //--------------------------------------------------
        IDLE: begin

            if(valid_in) begin

                if(rw_in) begin
                    pwrite      <= 1'b1;
                    pwadd       <= addr_in;
                    pwdata      <= data_in;
                    bus_update  <= 1'b0;
                end
                else if(!rw_in) begin
                    pwrite      <= 1'b0;
                    pwadd       <= addr_in;
                    valid_out   <= 1'b0;
                end

                if(addr_in >= S1_MIN_ADDR && addr_in < S1_MAX_ADDR)
                    psel[0] <= 1'b1;
                else if(addr_in >= S2_MIN_ADDR && addr_in < S2_MAX_ADDR)
                    psel[1] <= 1'b1;
                else if(addr_in >= S3_MIN_ADDR && addr_in < S3_MAX_ADDR)
                    psel[2] <= 1'b1;
                else if(addr_in >= S4_MIN_ADDR && addr_in < S4_MAX_ADDR)
                    psel[3] <= 1'b1;

            end
            else begin
                valid_out <= 1'b0;
                psel      <= 4'b0;
            end

        end

        //--------------------------------------------------
        // SETUP
        //--------------------------------------------------
        SETUP: begin

            if(bus_update) begin

                if(rw_in) begin
                    pwrite      <= 1'b1;
                    pwadd       <= addr_in;
                    pwdata      <= data_in;
                    penable_en  <= 1'b1;
                end
                else if(!rw_in) begin
                    pwrite      <= 1'b0;
                    pwadd       <= addr_in;
                    valid_out   <= 1'b0;
                    penable_en  <= 1'b1;
                end

            end
            else begin

                if(rw_in) begin
                    penable_en <= 1'b1;
                end
                else if(!rw_in) begin
                    penable_en <= 1'b1;
                    valid_out  <= 1'b0;
                end

            end

        end

        //--------------------------------------------------
        // ACCESS
        //--------------------------------------------------
        ACCESS: begin

            if(pwrite) begin

                if(pready) begin

                    penable_en <= 1'b0;

                    if(!more_transfer) begin
                        psel       <= 1'b0;
                        bus_update <= 1'b0;
                    end
                    else begin
                        psel       <= psel;
                        bus_update <= 1'b1;
                    end

                end

            end
            else if(!pwrite) begin

                if(pready) begin

                    data_out   <= prdata;
                    penable_en <= 1'b0;
                    valid_out  <= 1'b1;

                    if(!more_transfer) begin
                        psel       <= 1'b0;
                        bus_update <= 1'b0;
                    end
                    else begin
                        psel       <= psel;
                        bus_update <= 1'b1;
                    end

                end

            end

        end

        endcase

    end
end

endmodule
