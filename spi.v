


`timescale 1ns / 1ps

module spi_master(
    input iclk,                 // 4MHz system clock
    input miso,                 
    output sclk,               
    output reg mosi = 1'b0,     
    output reg cs = 1'b1,       
    output reg [14:0] acl_data = 15'b0 //accelerometer data
);

     reg sclk_control = 1'b0;        // Gating signal for the sclk output
    reg clk_reg = 1'b1;
    always @(posedge iclk) begin
        if (sclk_control) begin
            clk_reg <= ~clk_reg;
        end
    end

    

    reg [7:0] tx_shift_reg;         // Shift register for data transmission
    reg [7:0] rx_data;              // Register to hold received byte
    reg [15:0] X, Y, Z;             // Registers for 3-axis data

    // Counters for managing data transfer
    reg [2:0] bit_counter;          // Counts 8 bits for a byte shifting
    reg [2:0] byte_counter;         // Counts which byte is being read 
    reg [31:0] timer = 32'b0;       // Start timer at 0 

    // State machine definition
    localparam [3:0] S_POWER_UP         = 4'h0, // power-up state at the start
                     S_INIT_WRITE_CMD   = 4'h1, // Load write command
                     S_INIT_WRITE_ADDR  = 4'h2, // Load register address
                     S_INIT_WRITE_DATA  = 4'h3, // Load data to write
                     S_SHIFT_BYTE       = 4'h4, // state for shifting 1 byte to MOSI
                     S_WAIT_VALID_DATA  = 4'h5, // Wait for sensor to stabilize
                     S_READ_CMD         = 4'h6, // Load read command
                     S_READ_ADDR        = 4'h7, // Load starting read address
                     S_READ_CYCLE       = 4'h8, // State to manage receiving 6 bytes
                     S_WAIT_NEXT_READ   = 4'h9, // Delay to set 100Hz sample rate
                     S_END_TRANSACTION  = 4'hA; // De-assert CS and latch data

    reg [3:0] state_reg = S_POWER_UP, next_state;


    always @(posedge iclk) begin
        timer <= timer + 1;
        state_reg <= next_state;
    end

  
    always @(*) begin
        // Default values
        next_state = state_reg;
        mosi = tx_shift_reg[7]; 
        sclk_control = 1'b0;
        cs = 1'b1;

        case (state_reg)
            S_POWER_UP: begin
                cs = 1'b1;
                if (timer == 32'd23999) begin // Wait 6ms (this is in sensor datasheet)
                    timer = 32'b0;
                    next_state = S_INIT_WRITE_CMD;
                end
            end

            S_INIT_WRITE_CMD: begin
                cs = 1'b0;
                tx_shift_reg = 8'h0A; // Write command
                bit_counter = 3'd7;
                next_state = S_SHIFT_BYTE;
            end

            S_INIT_WRITE_ADDR: begin
                cs = 1'b0;
                tx_shift_reg = 8'h2D; // Address for power mode
                bit_counter = 3'd7;
                next_state = S_SHIFT_BYTE;
            end

            S_INIT_WRITE_DATA: begin
                cs = 1'b0;
                tx_shift_reg = 8'h02; // Data for measurement mode
                bit_counter = 3'd7;
                next_state = S_SHIFT_BYTE;
            end

            S_SHIFT_BYTE: begin
                cs = 1'b0;
                sclk_control = 1'b1;
                if (clk_reg == 1'b0 && timer[1:0] == 2'b10) begin
                    tx_shift_reg = tx_shift_reg << 1; //Shiftign MSB side
                    rx_data = {rx_data[6:0], miso};
                    if (bit_counter == 3'b0) begin
                        // Determine where to go after byte is shifted
                        case (next_state) // Check where we came from
                            S_INIT_WRITE_CMD:  next_state = S_INIT_WRITE_ADDR;
                            S_INIT_WRITE_ADDR: next_state = S_INIT_WRITE_DATA;
                            S_INIT_WRITE_DATA: next_state = S_END_TRANSACTION;
                            S_READ_CMD:        next_state = S_READ_ADDR;
                            S_READ_ADDR:       next_state = S_READ_CYCLE;
                            S_READ_CYCLE:      next_state = S_READ_CYCLE;
                            default:           next_state = S_POWER_UP; //in case of error
                        endcase
                    end else begin
                        bit_counter = bit_counter - 1;
                    end
                end
            end
            
            S_END_TRANSACTION: begin
                cs = 1'b1; // De-assert CS
                timer = 32'b0;
                next_state = S_WAIT_VALID_DATA; // Assume end of init
                if (state_reg == S_READ_CYCLE) begin // If we just finished a read
                    acl_data <= {X[11:7], Y[11:7], Z[11:7]};
                    next_state = S_WAIT_NEXT_READ;
                end
            end

            S_WAIT_VALID_DATA: begin
                cs = 1'b1;
                if (timer == 32'd159999) begin // Wait 40ms
                    timer = 32'b0;
                    byte_counter = 3'b0;
                    next_state = S_READ_CMD;
                end
            end

            S_READ_CMD: begin
                cs = 1'b0;
                tx_shift_reg = 8'h0B; // Read command
                bit_counter = 3'd7;
                next_state = S_SHIFT_BYTE;
            end

            S_READ_ADDR: begin
                cs = 1'b0;
                tx_shift_reg = 8'h0E; // Start address for X_LSB
                bit_counter = 3'd7;
                next_state = S_SHIFT_BYTE;
            end
            
            S_READ_CYCLE: begin
                cs = 1'b0;
                // Latch the received byte from the previous shift
                case(byte_counter)
                    3'd0: X[7:0]   <= rx_data;
                    3'd1: X[15:8]  <= rx_data;
                    3'd2: Y[7:0]   <= rx_data;
                    3'd3: Y[15:8]  <= rx_data;
                    3'd4: Z[7:0]   <= rx_data;
                    3'd5: Z[15:8]  <= rx_data;
                endcase
                
                if (byte_counter == 3'd5) begin
                    next_state = S_END_TRANSACTION;
                end else begin
                    byte_counter = byte_counter + 1;
                    tx_shift_reg = 8'h00; // Send dummy bits for read
                    bit_counter = 3'd7;
                    next_state = S_SHIFT_BYTE;
                end
            end

            S_WAIT_NEXT_READ: begin
                cs = 1'b1;
                if (timer == 32'd39999) begin // Wait ~10ms for 100Hz rate
                    timer = 32'b0;
                    byte_counter = 3'b0;
                    next_state = S_READ_CMD;
                end
            end
            
        endcase
    end

    assign sclk = (sclk_control) ? clk_reg : 1'b0;

endmodule