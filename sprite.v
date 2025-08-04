`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.04.2025 00:09:01
// Design Name: 
// Module Name: sprite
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


module sprite(
    input clk_pix,
    input reset,
    input line,
    input [15:0] sx,
    input [15:0] sy,
    input [15:0] sprx,
    input [15:0] spry,
    output reg pix,
    output reg drawing    
    );
    
    reg [7:0] bmap [7:0];
     reg [2:0] bmap_x,bmap_y;
   always @(*) begin
  case (bmap_y)
    0: pix = (bmap_x == 0);
    1: pix = (bmap_x <= 1);
    2: pix = (bmap_x <= 2);
    3: pix = (bmap_x <= 3);
    4: pix = (bmap_x <= 4);
    5: pix = (bmap_x <= 5);
    6: pix = (bmap_x == 0) || (bmap_x <= 2) || (bmap_x >= 5);
    7: pix = (bmap_x <= 1) || (bmap_x >= 5);
    default: pix = 0;
  endcase
end
    
    parameter SPR_SCALE=3;
    parameter SX_OFFS=2;
    parameter SPR_HEIGHT=8,SPR_WIDTH=8;
   
    reg [2:0] cnt_x;
    reg [15:0] sprx_r,spry_r;
    reg [15:0] spr_diff;
    
    reg spr_active ,spr_begin,spr_end,line_end;
    
    always@(*) begin
    spr_diff = (sy-spry_r) >>> SPR_SCALE;
    spr_active = (spr_diff >= 0 ) && (spr_diff < SPR_HEIGHT);
    spr_begin = (sx>=sprx_r - SX_OFFS);
    spr_end = (bmap_x ==SPR_WIDTH -1);
    line_end = (sx==640-SX_OFFS);
    end
     
     reg [2:0] state;
    parameter IDLE=3'b000,REG_POS=3'b001,ACTIVE=3'b010,
                WAIT_POS=3'b011,SPR_LINE=3'b100,WAIT_DATA=3'b101;
                
    always @(posedge clk_pix) begin
    
    if(reset) begin
            state<=IDLE;
            bmap_x    <= 0;
            bmap_y <= 0;
            cnt_x  <= 0;
            sprx_r <= 0;
            spry_r <= 0;
            pix <= 0;
            drawing <= 0;
    end else if(line) begin    
     state <= REG_POS;
            pix <= 0;
            drawing<= 0;
    end else begin
        case(state)
        REG_POS: begin
                    state  <= ACTIVE;
                    sprx_r <= sprx;
                    spry_r <= spry;
                end
                ACTIVE: state <= spr_active ? WAIT_POS : IDLE;
                WAIT_POS: begin
                    if (spr_begin) begin
                        state  <= SPR_LINE;
                        bmap_x <= 0;
                        bmap_y <= spr_diff;
                        cnt_x  <= 0;
                    end
                end
                SPR_LINE: begin
                    // output pixel data
                    pix     <= bmap[bmap_y][bmap_x];
                    drawing <= 1;
                    // advance X (with scaling)
                    if (SPR_SCALE == 0 || cnt_x == (2**SPR_SCALE)-1) begin
                        cnt_x <= 0;
                        if (spr_end || line_end) state <= WAIT_DATA;
                        else begin
                            bmap_x <= bmap_x + 1;
                        end
                    end else begin
                        cnt_x <= cnt_x + 1;
                    end
                end
                WAIT_DATA: begin
                    state   <= IDLE;
                    pix     <= 0;
                    drawing <= 0;
                end
                default: state <= IDLE;
        
        endcase
        
        end
    
    end
endmodule
