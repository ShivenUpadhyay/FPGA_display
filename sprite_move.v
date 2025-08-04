`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 22.04.2025 17:59:35
// Design Name: 
// Module Name: sprite_move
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


module sprite_move(
    input rst_pix,
    input clk_pix,
    input frame,
    input left,
    input right,
    input up,
    input down,
    output reg [15:0] sprx,
    output reg [15:0] spry
    );
    
     parameter H_RES=640,V_RES=480;
     parameter SPR_WIDTH=8,SPR_HEIGHT=8,SPR_SCALE=3,//8x scale
     SPR_DATAW =1,
     SPR_DRAWW = SPR_WIDTH*2**SPR_SCALE,//draw width
     SPR_DRAWH =SPR_HEIGHT*2**SPR_SCALE,//draw height
     SPR_SPX=4;//horizontal speed(pixels/frame)     
    
  
   always @(posedge clk_pix) begin
    if (rst_pix) begin
      sprx <= (H_RES/2) - SPR_DRAWW;
      spry <= (V_RES/2) - SPR_DRAWH;
    end
    else if (frame) begin
      // move right
      if ( right && (sprx + SPR_DRAWW + SPR_SPX <= H_RES) )
        sprx <= sprx + SPR_SPX;

      // move left
      if ( left  && (sprx >= SPR_SPX) )
        sprx <= sprx - SPR_SPX;

      // move down
      if ( down && (spry + SPR_DRAWH + SPR_SPX <= V_RES) )
        spry <= spry + SPR_SPX;

      // move up
      if ( up   && (spry >= SPR_SPX) )
        spry <= spry - SPR_SPX;
    end
  end
endmodule
