
`timescale 1ns / 1ps



module top(
    input CLK100MHZ,  
    input reset,          
    input ACL_MISO,             
    output ACL_MOSI,            
    output ACL_SCLK,            
    output ACL_CSN,
    output VGA_hsync,
    output VGA_vsync,
    output [3:0] VGA_red,
    output [3:0] VGA_green,
    output [3:0] VGA_blue            
               
    );
    wire up,down,left,right;
    wire w_4MHz,DP;
    wire [14:0] acl_data;
    wire [6:0] SEG;
    wire [7:0] AN;
    wire [10:0] acl;
    wire clk_60,clk_100;
        
    (*DONT_TOUCH = "TRUE"*) iclk_gen clock_generation(
        .CLK100MHZ(CLK100MHZ),
        .clk_4MHz(w_4MHz)
    );
    
   (*DONT_TOUCH = "TRUE"*)  spi_master master(
        .iclk(w_4MHz),
        .miso(ACL_MISO),
        .sclk(ACL_SCLK),
        .mosi(ACL_MOSI),
        .cs(ACL_CSN),
        .acl_data(acl_data)
    );
    

 wire [4:0] disp_outx,disp_outy;
    
 (*DONT_TOUCH = "TRUE"*)AccelToDisplacement p3(
   .clk_100(clk_100),
   .reset(reset),
   .acl(acl),
   .disp_outx(disp_outx),
   .disp_outy(disp_outy)
   );
   
 (*DONT_TOUCH = "TRUE"*) distodisp p4(
    .clk_60(clk_60),
    .reset(reset),
    .disp_outx(disp_outx),
    .disp_outy(disp_outy),
    .up(up),
    .down(down),
    .right(right),
    .left(left)
    );
    
    (*DONT_TOUCH = "TRUE"*) disp_top display_module(
    .clk_100m(CLK100MHZ),
    .rst(reset),
    .VGA_hsync(VGA_hsync),
    .VGA_vsync(VGA_vsync),
    .VGA_red(VGA_red),
    .VGA_green(VGA_green),
    .VGA_blue(VGA_blue),
    .up(up),
    .down(down),
    .right(right),
    .left(left),
    .rst_pix(reset)
    
    );
    
    (*DONT_TOUCH = "TRUE"*)clk_div_100hz clk_100hz_div (
    .CLK100MHZ(CLK100MHZ),
    .reset(reset),
    .clk_100(clk_100)
);

  (*DONT_TOUCH = "TRUE"*) clk_div_60hz clk_60_div(
   .CLK100MHZ(CLK100MHZ),
   .reset(reset),
   .clk_60(clk_60)
);


 assign acl=acl_data[14:5];  
    
endmodule
