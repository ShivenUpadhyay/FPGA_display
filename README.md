Verilog project to take data from a ADXL345 accel and covert the data into movement on screen
output usign a VGA port and 4 bit color (resolution 640*480 at 60fps  pixel clock-25.2 mhz)
used a clocking wizard IP for the zedboard to create the pixel clock at an accurate 25.2 MHZ

speed of sprite can be adjusted by changing the SPR_SPX=4;//horizontal speed(pixels/frame) in sprite_move.v file 
