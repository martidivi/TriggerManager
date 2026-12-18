`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 12/15/2026 10:49:54 AM
// Design Name: 
// Module Name: time_counter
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


module time_counter(
    input clk,
    input rst,
    input latch,
    input enable,
    output [31:0] out_latch // to be used into microblaze for counter readout
    );

        
    // internal registers    
    reg [31:0] count_total = 0; // total counts, to be latched

    reg [1:0] latch_reg;
    reg [31:0] count_latch;
    
    // save previous input
    // used to count only once per pulse, even for long ones
    always @(posedge clk)
    begin        
        latch_reg[0] <= latch;
        latch_reg[1] <= latch_reg[0];
    end
    

    // counter block
    always @(posedge clk)
    begin
        
        // counts to be latched (for raw trigger pulses counting)
        if(rst) // total counts to be latched (reset only if an external reset signal is sent)
        begin
            count_total <= 32'b0;
        end
         
        else
        begin
            if(enable)
            begin
                count_total <= count_total + 32'b1; // add 1
            end
            if(latch_reg[1] & ~latch_reg[0]) // check if latch_reg has changed 1->0; if so, update count_latch
            begin
                count_latch <= count_total; // latch the total counts
            end
        end
    end
    
    assign out_latch = count_latch;
    
endmodule
