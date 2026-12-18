`timescale 1ns / 1ps

/* 
=======================================================================
=======================================================================

Module to prescale an input signal by a factor N 
Used for prescaling the raw trigger

=======================================================================
=======================================================================
*/


module prescaler #(
	//parameter [31:0] PRESCALING_FACTOR = 3
	// comment if using trigger control
)(
	input wire clk,
	input wire [31:0] in, // raw trigger counts

	input wire [31:0] PRESCALING_FACTOR,
	// decomment if using trigger control

	output reg done = 0, // initialized for sim
	output reg out = 0 // initialized for sim
);


// prendiamo in giro il 100 MHz
    reg [31:0] prescaling_factor_reg;
    always @(posedge clk) begin
        prescaling_factor_reg <= PRESCALING_FACTOR;
    end
 /////   
    
	always @(posedge clk) begin
		// activate done if the counts reach the desired prescaling factor 
		if(in >= prescaling_factor_reg) begin
			done <= 1'b1;
			out <= 1'b1;
		end
		
		else begin
			done <= 1'b0;
			out <= 1'b0;
		end
	end 



endmodule
