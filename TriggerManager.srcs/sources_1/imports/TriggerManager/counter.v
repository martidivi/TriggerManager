`timescale 1ns / 1ps

/*
=======================================================================
=======================================================================

Main counter
Protection from gliches: only counts once per pulses, no matter how long

=======================================================================
=======================================================================
*/


module counter(
    input clk,
    input in,
    input rst,
    input rst_total, // for resetting total counts to be latched (ignoring prescaling)
    input latch,
    input enable, // enable the counter (for trigger selection)
    output [31:0] out_latch, // to be used into microblaze for counter readout
    output [31:0] out // 31 bits wire
    );

        
    // internal registers
    reg prev_in = 0; // initialized for sim
    reg [31:0] count = 0; // initialized for sim // it counts until prescaling is done (not storing total counts)
    
    reg [31:0] count_total = 0; // total counts, to be latched

    reg [1:0] latch_reg;
    reg [31:0] count_latch;
    
    // save previous input
    // used to count only once per pulse, even for long ones
    always @(posedge clk)
    begin
        prev_in <= in;
        
        latch_reg[0] <= latch;
        latch_reg[1] <= latch_reg[0];
    end
    

    // counter block
    always @(posedge clk)
    begin
        // condition for enabling the counter
        if(enable)
        begin
            // 1. counts to prescaler
            if(rst) // counts to be sent to prescaler (reset also if prescaling is done)
            begin
                count <= 32'b0;
            end
            
            else
            begin
                if(in & ~prev_in)
                begin
                    count <= count + 32'b1; // add 1
                end
            end
            
            // 2. counts to be latched (for raw trigger pulses counting)
            if(rst_total) // total counts to be latched (reset only if an external reset signal is sent)
            begin
                count_total <= 32'b0;
            end
             
            else
            begin
                if(in & ~prev_in)
                begin
                    count_total <= count_total + 32'b1; // add 1
                end
                if(latch_reg[1] & ~latch_reg[0]) // check if latch_reg has changed 1->0; if so, update count_latch
                begin
                    count_latch <= count_total; // latch the total counts
                end
            end
        end
    end
    
    assign out_latch = count_latch;
    assign out = count;
    
endmodule
