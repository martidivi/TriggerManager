/******************************************************************************
* Copyright (C) 2023 Advanced Micro Devices, Inc. All Rights Reserved.
* SPDX-License-Identifier: MIT
******************************************************************************/
/*
 * triggermanager.c: simple test application
 *
 * This application configures UART 16550 to baud rate 9600.
 * PS7 UART (Zynq) is not initialized by this application, since
 * bootrom/bsp configures it to baud rate 115200
 *
 * ------------------------------------------------
 * | UART TYPE   BAUD RATE                        |
 * ------------------------------------------------
 *   uartns550   9600
 *   uartlite    Configurable only in HW design
 *   ps7_uart    115200 (configured by bootrom/bsp)
 */

#include <stdio.h>
#include "platform.h"
#include "xil_printf.h"
#include "xil_io.h" // for working with register bank
#include "sleep.h"

#include "xuartlite_l.h" // for inserting a SINGLE input char (es. 4)

#include "xparameters.h" // for device IDs
#include "xil_types.h" // basic types (u32 -> unsigned int, u8 -> unsigned char, etc.)

#define MEM_BASEADDRESS XPAR_REGISTER_BANK_0_BASEADDR  // address: , choosen name: 

// Output registers IDs
#define CONTROL_ID 0  
#define PRESCALER_ID 1  
#define TRIGGER_ID 2  
#define BUSY_ID 3 
// Input registers IDs
#define TRIGGER_COUNTER_ID 16
#define TOTAL_TIME_ID 17
#define LIVE_TIME_ID 18


// =======================================================================
// ======                         HELPER                            ======
// ====== Function to read input characters until Enter (\r or \n)  ======
// =======================================================================

u32 read_number(){
    // initialize number
    u32 num = 0; // number to be returned
    u8 c; // char from user input

    while(1){
        // c from user input
        c = XUartLite_RecvByte(XPAR_AXI_UARTLITE_0_BASEADDR);
        // show input on screen
        //xil_printf("%c", c);


        if(c >= '0' && c <= '9'){
            // pass to integer number (ASCII stuff)
            c = c - '0';

            // increment num
            num = (num * 10) + c;
        }

        // break if user pressed Enter
        else if(c == '\n' || c == '\r'){
            break;
        }

        else{
            xil_printf("\nInvalid input will be ignored\n");

            // continue
            continue; 
        }

    } // while end

    return num;
}







// =======================================================================
// ======                          MAIN                             ======
// =======================================================================

int main() {
    init_platform();

    
    // Parameters to set (initialized)
    u32 prescaling_factor = 3;
    u32 trg_duration = 4;
    u32 busy_duration = 64;
    u32 control = 0;

    // Parameters to read (declared)
    u32 control_status;
    u32 trg_counter;
    u32 tot_time;
    u32 lv_time;
 
    xil_printf("Entered function main\r\n");
 

    // Loop forever
    while (1) {

        // Print a menu
        xil_printf("=== Menu to set parameters ===\n");
        xil_printf("Press 0 to set control;\n");
        xil_printf("Press e to change enable status;\n");
        xil_printf("Press 1 to set prescaling factor;\n");
        xil_printf("Press 2 to set trigger duration;\n");
        xil_printf("Press 3 to set busy duration;\n");
        xil_printf("Press 4 to see current parameters status;\n");
        xil_printf("Press 5 to read input rate, total and live time and trigger counts.\n");

        u8 choice = XUartLite_RecvByte(XPAR_AXI_UARTLITE_0_BASEADDR);
        // show input on screen
        //xil_printf("%c", choice);
        // new line
        xil_printf("\r\n");

        if(choice != '0' && choice != 'e' && choice != '1' && choice != '2' && choice != '3' && choice != '4' && choice != '5'){
            xil_printf("Invalid input\n");

            // Return to while start
            continue;
        }


        if(choice == '4'){
            // Look at current status
            xil_printf("Parameters are currently set to:\n");
            xil_printf("Prescaling factor: %u\n", prescaling_factor);
            xil_printf("Trigger duration: %u\n", trg_duration);
            xil_printf("Busy duration: %u\n", busy_duration);
            xil_printf("Control: %u\n", control);
            xil_printf("---\n");
        }
        
        else if(choice == '0'){
    
            xil_printf("Insert value: ");

            // Set control, (32-bit register) that drives control bits on the FPGA:
            // - bit 0  (control[0]): resets main_counter (active high, combined with prescale_done)
            // - bit 1 (control[1]): enables main_counter (active high)
            // - bit 31 (control[31]): triggers the latching of the counter value into trigger_counter on its falling edge (control[31] 1 -> 0)

            control = read_number();

            // Write control to address MEM_BASEADDRESS + CONTROL_ID*4
            Xil_Out32(MEM_BASEADDRESS + CONTROL_ID*4, control);
            sleep(1); // sleep for 1 sec (hold control value)
            Xil_Out32(MEM_BASEADDRESS + CONTROL_ID*4, 0);   // set control to 0

        }

        else if(choice == 'e'){
            // Look at current status of control bits
            control_status = Xil_In32(MEM_BASEADDRESS + CONTROL_ID*4);

            // Change status ONLY of bit 1
            Xil_Out32(MEM_BASEADDRESS + CONTROL_ID*4, control_status ^ 0x00000002);

        }

        else if(choice == '5'){
            // Look at current status of control bits
            control_status = Xil_In32(MEM_BASEADDRESS + CONTROL_ID*4);

            // Activate latch (from control[31] bit)
            Xil_Out32(MEM_BASEADDRESS + CONTROL_ID*4, control_status | 0x80000000); // set 31st bit to 1
            //sleep(1); // zzz for 1 sec

            // Deactivate latch. Falling edge of control[31] triggers latching of the counter value
            Xil_Out32(MEM_BASEADDRESS + CONTROL_ID*4, control_status & ~0x80000000);   // set 31st bit to 0
            //sleep(1); // zzz for 1 sec

            trg_counter = Xil_In32(MEM_BASEADDRESS + TRIGGER_COUNTER_ID*4);
            tot_time = Xil_In32(MEM_BASEADDRESS + TOTAL_TIME_ID*4);
            lv_time = Xil_In32(MEM_BASEADDRESS + LIVE_TIME_ID*4);
            

            xil_printf("Trigger counts: %u counts\n", trg_counter);
            xil_printf("Total time: %u counts [200 ns]\n", tot_time);
            xil_printf("Live time: %u counts [200 ns].\n", lv_time);
        }


        else if(choice == '1'){
            xil_printf("Insert value: ");

            
            // Set prescaling_factor 
            prescaling_factor = read_number();

            // Write prescaling_factor to address MEM_BASEADDRESS + PRESCALER_ID*4
            Xil_Out32(MEM_BASEADDRESS + PRESCALER_ID*4, prescaling_factor);
        }

        else if(choice == '2'){
            xil_printf("Insert value: ");

            
            // Set trg_duration
            trg_duration = read_number();

            // Write trg_duration to address MEM_BASEADDRESS + TRIGGER_ID*4
            Xil_Out32(MEM_BASEADDRESS + TRIGGER_ID*4, trg_duration);
        }

        else if(choice == '3'){
            xil_printf("Insert value: ");

            
            // Set busy_duration
            busy_duration = read_number();

            // Write busy_duration to address MEM_BASEADDRESS + BUSY_ID*4
             Xil_Out32(MEM_BASEADDRESS + BUSY_ID*4, busy_duration);

        }

        // new line
        xil_printf("\r\n");

    } // while end
    
    cleanup_platform();


}
