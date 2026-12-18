`timescale 1ns / 1ps

/* 
=======================================================================
=======================================================================

Module to shape the output signal
It counts until a configurable number of clock cycles
It's a counter!
Used for shaping trigger signal after prescaler and for busy

=======================================================================
=======================================================================
*/


module shaper #(
    //parameter [31:0] DURATION = 4
    // comment if using trigger control
)(
    input wire clk,
    input wire busy,
    input wire in,

    input wire [31:0] DURATION,
    // decomment if using trigger control

    output reg out = 0 // initialized for sim
);

    reg counter_reset = 0; // initialized for sim // reset out at the end of counting
    reg [31:0] counts = 0; // initialized for sim // count clk cycles until in is high

// prendiamo in giro il 100 MHz
    reg [31:0] duration_reg;
    always@(posedge clk) begin
        duration_reg <= DURATION;
    end
////

    always @(posedge clk) begin
        // reset the counter if reset is true
        if(counter_reset) begin
            out <= 1'b0;
        end

        // if input (es. pre-trigger for the trigger shaper) is high, out up if not busy, else change it to 0
        else if(in) begin
            out <= 1'b1 & ~busy; // busy in action!!
        end

        // leaving it up, but for how long?
        // counter for the shaper
        if(out) begin
            counts <= counts + 32'b1; // increment if input pulse
        end   

        // if it has reached the maximum DURATION, reset the counter
        if(counts >= duration_reg) begin
            counter_reset <= 1;
            counts <= 32'b0;
        end 
        
        // otherwise, continue
        else begin
            counter_reset <= 0; 
         end
    end

endmodule