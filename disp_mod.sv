`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 21.03.2025 16:15:59
// Design Name: 
// Module Name: disp_mod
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


module display_480p #(
    CORDW=16,    
    H_RES=640,   
    V_RES=480,   
    H_FP=16,     
    H_SYNC=96,   
    H_BP=48,     
    V_FP=10,     
    V_SYNC=2,    
    V_BP=33,     
    H_POL=0,     
    V_POL=0      
    ) (
    input  wire logic clk_pix, 
    input  wire logic rst_pix, 
    output      logic hsync,   
    output      logic vsync,   
    output      logic de,      
    output      logic frame,   
    output      logic line,    
    output      logic signed [CORDW-1:0] sx, 
    output      logic signed [CORDW-1:0] sy  
    );

   
    localparam signed H_STA  = 0 - H_FP - H_SYNC - H_BP;    
    localparam signed HS_STA = H_STA + H_FP;                
    localparam signed HS_END = HS_STA + H_SYNC;             
    localparam signed HA_STA = 0;                           
    localparam signed HA_END = H_RES - 1;                   

    // vertical timings
    localparam signed V_STA  = 0 - V_FP - V_SYNC - V_BP;    
    localparam signed VS_STA = V_STA + V_FP;                
    localparam signed VS_END = VS_STA + V_SYNC;             
    localparam signed VA_STA = 0;                           
    localparam signed VA_END = V_RES - 1;                  

    logic signed [CORDW-1:0] x, y;  

    
    always_ff @(posedge clk_pix) begin
        hsync <= H_POL ? (x >= HS_STA && x < HS_END) : ~(x >= HS_STA && x < HS_END);
        vsync <= V_POL ? (y >= VS_STA && y < VS_END) : ~(y >= VS_STA && y < VS_END);
        if (rst_pix) begin
            hsync <= H_POL ? 0 : 1;
            vsync <= V_POL ? 0 : 1;
        end
    end

    
    always_ff @(posedge clk_pix) begin
        de    <= (y >= VA_STA && x >= HA_STA);
        frame <= (y == V_STA  && x == H_STA);
        line  <= (x == H_STA);
        if (rst_pix) begin
            de <= 0;
            frame <= 0;
            line <= 0;
        end
    end

   
    always_ff @(posedge clk_pix) begin
        if (x == HA_END) begin 
            x <= H_STA;
            y <= (y == VA_END) ? V_STA : y + 1;  
        end else begin
            x <= x + 1;
        end
        if (rst_pix) begin
            x <= H_STA;
            y <= V_STA;
        end
    end


    always_ff @ (posedge clk_pix) begin
        sx <= x;
        sy <= y;
        if (rst_pix) begin
            sx <= H_STA;
            sy <= V_STA;
        end
    end
endmodule
