`timescale 1ns / 1ps



module disp_top(
    input clk_100m,
    input rst,
    output reg VGA_hsync,
    output reg VGA_vsync,
    output reg [3:0] VGA_red,
    output reg [3:0] VGA_green,
    output reg [3:0] VGA_blue,
    input up,
    input down,
    input right,
    input left,
    input rst_pix
    
    );
    
   wire [15:0] sprx,spry;
    wire clk_pix_locked;
    wire clk_pix;  
    wire [15:0] sx,sy;
    wire hsync,vsync,de;  
    wire [3:0] red,blue,green;   
    wire frame;
    wire line;
    
    
    display_480p mod480p(
    .clk_pix(clk_pix),
    .rst_pix(rst_pix),
    .sx(sx),
    .sy(sy),
    .hsync(hsync),
    .vsync(vsync),
    .de(de),
    .line(line),
    .frame(frame)
    );
  
    
     
      clk_wiz_0 instance1
   (
    // Clock out ports
    .clk_out1(clk_pix),     // output clk_out1
    // Status and control signals
    .reset(rst), // input reset
    .locked(clk_pix_locked),       // output locked
   // Clock in ports
    .clk_in1(clk_100m)      // input clk_in1
);

  (*DONT_TOUCH = "TRUE"*)  sprite_move s_mov1(
    .rst_pix(rst_pix),
    .clk_pix(clk_pix),
    .frame(frame),
    .left(left),
    .right(right),
    .up(up),
    .down(down),
    .sprx(sprx),
    .spry(spry)
    );
    

   wire pix;
   wire drawing;
   
  (*DONT_TOUCH = "TRUE"*) sprite sprite1(
         .clk_pix(clk_pix),
        .reset(rst_pix),
        .line(line),
        .sx(sx),
        .sy(sy),
        .sprx(sprx),
        .spry(spry),
        .pix(pix),
        .drawing(drawing)
   );
    
//    always @(*) begin
//  if (sx == sprx && sy == spry) begin
//    paint_r = 4’hF; paint_g = 4’hF; paint_b = 4’hF;
//  end else begin
 reg [3:0] paint_r, paint_g, paint_b;
    always @(*) begin
  if (sx == sprx && sy == spry) begin
    paint_r = 4'hF; paint_g = 4'hF; paint_b = 4'hF;
  end else begin
    paint_r = (drawing && pix) ? 4'hF : 4'h1;
    paint_g = (drawing && pix) ? 4'hC : 4'h3;
    paint_b = (drawing && pix) ? 4'h0 : 4'h7;
  end
end

    // display colour: paint colour but black in blanking interval
    reg [3:0] display_r, display_g, display_b;
    always@(*) begin
        display_r = (de) ? paint_r : 4'h0;
        display_g = (de) ? paint_g : 4'h0;
        display_b = (de) ? paint_b : 4'h0;
    end
    
    always@(posedge clk_pix) begin
    VGA_hsync <= hsync;
    VGA_vsync <= vsync;
   VGA_red <= display_r;
    VGA_green <= display_g;
    VGA_blue <= display_b;
    end
    
    
    
endmodule
