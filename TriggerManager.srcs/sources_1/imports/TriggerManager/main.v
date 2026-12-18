`timescale 1ns / 1ps

/*
=======================================================================
=======================================================================

Main module
It instatiates other modules (counter, prescaler, shaper) to build 
a prescaler with a busy
It connects the module to the board input and output ports
It also instantiates a vio counter

=======================================================================
=======================================================================
*/


module main(
    input wire clk,
    input wire ja, // input raw signal

    // inputs from setting parameters from MicroBlaze blocks
//input wire [31:0] prescaling_factor,
//    input wire [31:0] trg_duration,
//    input wire [31:0] busy_duration,
// decomment if trigger control

    input [1:0] btn,
    input uart_rx,

    output [2:0] out, // 3 bits 
    
    output uart_tx
    );
    
    // internal wires
    wire in;
    wire rst;
    wire rst_total;
    wire [31:0] counts;
    wire [31:0] counts_latch;
    wire prescale_done;
    wire pretrg;
    wire trg;
    wire busy;
    wire clk_5; // 5 MHz clock
    wire clk_120; // 120 MHz clock
    
    wire [31:0] control;
    wire [31:0] prescaling_factor;
    wire [31:0] trg_duration;
    wire [31:0] busy_duration;
    wire [31:0] tot_time; 
    wire [31:0] lv_time; 


    // internal registers
    reg [1:0] ja_reg;
    
    // for protection from glitches
    always @(posedge clk_120) begin
        ja_reg[0] <= ja;
        ja_reg[1] <= ja_reg[0];
    end
    
    // =======================================================================
    // =======================================================================
    
    // TOTAL TIME
    
    time_counter total_time(
        .clk(clk_5),
        .rst(control[0]),
        .latch(control[31]),
        .enable(1'b1),       // always enabled
        .out_latch(tot_time) // to be used into microblaze for counter readout
    );
    
    
    // =======================================================================
    // =======================================================================
    
    // LIVE TIME (busy not active, system can accept input pulses)
    
    time_counter live_time(
        .clk(clk_5),
        .rst(control[0]),
        .latch(control[31]),
        .enable(~busy),     // enabled when busy is not active
        .out_latch(lv_time) // to be used into microblaze for counter readout
    );
    
    // =======================================================================
    // =======================================================================
    
    // MAIN COUNTER

    counter main_counter (
        .clk(clk_120), 
        .in(&ja_reg),                     // and between its 2 bits (protects from glitches)
        .latch(control[31]),
        .enable(control[1]),              
        .rst(prescale_done | control[0]), // for prescaling: reset counting also if prescaling is done
        .rst_total(control[0]),           // reset total counts (to be latched) only if an external reset signal is sent
        .out_latch(counts_latch),
        .out(counts)
    );
   
    
    // =======================================================================
    // =======================================================================

    // PRESCALER

    prescaler #(
    
    ) trigger_prescaler (
        .clk(clk_120),
        .in(counts),            // counts from main_counter
        
        .PRESCALING_FACTOR(prescaling_factor),

        .done(prescale_done),   // resets main_counter
        .out(pretrg)            // goes to trigger shaper as input
    );
    


    // =======================================================================
    // =======================================================================
    
    // SHAPED TRIGGER SIGNAL

    shaper #(
    
    ) trigger_shaper (
        .clk(clk_120), .busy(busy), 
        
        .DURATION(trg_duration),

        .in(pretrg), .out(trg)
    );
        

    // =======================================================================
    // =======================================================================
    
    // BUSY SIGNAL

    shaper #(

    ) busy_shaper (
        .clk(clk_120), .busy(1'b0), // no need for a busy, always set to 0
        
        .DURATION(busy_duration),

        .in(trg), .out(busy)
    );
    
    
    // =======================================================================
    // =======================================================================
    
    // OUTPUTS

    assign out[0] = &ja_reg; // counter input
    assign out[1] = busy;
    assign out[2] = trg;
    
    // =======================================================================
    // =======================================================================
    tmbmicro_wrapper tmbmicro
   (.clk(clk),
    .clk_slow(clk_5),
    .clk_micro(clk_120),
   
    .control(control),
    
    .prescaling(prescaling_factor),
    
    .reset(~btn[0]),
    
    .trigger_shaper(trg_duration),
    .busy_shaper(busy_duration),
    
    .trigger_counter(counts_latch),
    
    .total_time(tot_time),
    .live_time(lv_time),
    
    .uart_rxd(uart_rx),
    .uart_txd(uart_tx)
    );
 

endmodule
