`timescale 1ns / 1ps

/*
=======================================================================
=======================================================================

Testbench module
The main module is fed with input pulses

=======================================================================
=======================================================================
*/


module TEST_main();
    
    parameter CLK_PERIOD = 84; // 84 ns ~ 1/(12 MHz)
    parameter CLK_PERIODS_IN_PULSE_PERIOD = 15; // o 30
    parameter DUTY_CYCLE_PERCENT = 20; // fixed parameter for the pulse generator

    parameter PULSE_PERIOD = CLK_PERIODS_IN_PULSE_PERIOD * CLK_PERIOD;
    parameter HIGH_TIME = (PULSE_PERIOD * DUTY_CYCLE_PERCENT) / 100;
    parameter LOW_TIME = PULSE_PERIOD - HIGH_TIME;

    reg clk;

    // define clock period
    always begin
        clk = 1'b0;
        #(CLK_PERIOD/2) clk = 1'b1;
        #(CLK_PERIOD/2);
    end

    reg ja;
    wire [2:0] out;
    wire ja_vis = out[0];
    wire busy = out[1];
    wire trg = out[2];

    // reg [31:0] prescaling_factor;
    // reg [31:0] trg_duration;
    // reg [31:0] busy_duration;
    // decomment if trigger control 
    
    // instantiate main module
    main unit_under_test (.clk (clk), .ja(ja), 
    
    //   .prescaling_factor(prescaling_factor),
    //    .trg_duration(trg_duration),
    //    .busy_duration(busy_duration),
        // decomment if trigger control

        .out(out));

    // ==========================
    // visualization
    initial begin
		$dumpfile("waves.vcd");
		$dumpvars(0, TEST_main);
	end
    // ==========================

    // test the unit with input pulses
    // define a task: send an input pulse with a defined duration
    task send_pulse;
        begin
            ja = 1'b1;
            #(HIGH_TIME);
            ja = 1'b0;
            #(LOW_TIME);
        end
    endtask

    // simulation
    initial begin
        // initialize signals
        ja = 1'b0;

        // prescaling_factor = 3;
        // trg_duration = 4;
        // busy_duration = 64;
        // decomment if trigger control
        
        #(CLK_PERIOD); // wait a bit before starting with pulses

        repeat (10) begin
            send_pulse;
        end

    $finish;
    end
    
endmodule