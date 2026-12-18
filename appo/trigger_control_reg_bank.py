'''

Code to control the trigger without opening Vitis terminal.
It provides functions to configure trigger parameters (control, set prescaling factor, set trigger and busy pulses duration). 

'''
# import Serial class from pyserial library
from serial import Serial 
# import serial_for_url for testing without a connected port
from serial import serial_for_url

#############################################################################################################################

'''
to check the connected ports: python -m serial.tools.list_ports
'''


# ===========================================================================================================================
# === PARAMETERS ============================================================================================================
# ===========================================================================================================================

# parameters for serial communication
PORT = "/dev/ttyUSB1" # set the correct port
BAUDRATE = 115200 # same baudrate (number of symbols transmitted per second) as in Vitis terminal

# command dictionary to map command names to their corresponding byte values
# each key is associated to a tuple (corresponding byte and description)
COMMANDS = {
    "reset": (b'0', "Press 1 to reset"), # command to set control
    "ps-factor": (b'1', "Set prescaling factor (e.g. 3)"), # command to set prescaling factor
    "trg-duration": (b'2', "Set trigger pulse duration (e.g. 4)"), # command to set trigger pulse duration
    "busy-duration": (b'3', "Set busy pulse duration (e.g. 64)"), # command to set busy pulse duration
    "status": (b'4', "Read current status of parameters"), # read current status of parameters
    "rate": (b'5', "Read raw counts, trigger rate and live time") # read raw trigger rate
}

# maximum value accepted as input parameter
MAX_VALUE = 2**32 - 1



# ===========================================================================================================================
# === FUNCTIONS =============================================================================================================
# ===========================================================================================================================

# 1. FUNCTION TO PRINT COMMANDS INFO
def info():
    '''
    Print the available commands and their descriptions.
    '''
    print("\nAvailable commands (0-3 for setting values):\n")
    # loop on COMMANDS dictionary to print each key and its description
    for key, (code, description) in COMMANDS.items():
        print(f"- {key}: {description}")
    print("\nPress q to quit")



# 2. FUNCTION TO SEND A COMMAND TO THE C CODE. CALLED MULTIPLE TIMES TO SET ALL THE PARAMETERS
def set_value(ser, command, value):
    '''
    Send commands to the C code. 
    The function accepts 3 inputs: 
        - serial opened port
        - a command (string) among the keys in COMMANDS dictionary
        - the corresponding value (int) the user wants to set
    The selected command is associated with its command number (byte COMMANDS) and sent to the C code.
    Then the inserted int value is set as the requested, corresponding parameter in the C code.
    '''

    # =============================== 
    # check if input values are valid
    if command not in COMMANDS or command == "status" or command == "rate":
        # raise error and exit the function
        print("Error: invalid input command for setting values. Check available commands with 'info'. Exiting the function...")
        return


    if value < 0:
        # negative value inserted. raise error and exit the function
        print("Error: invalid input value (negative value). Exiting the function...")
        return
 
    # check if value exceeds the maximum
    if value > MAX_VALUE :
        # value bigger than 2 ** 32 - 1. set the value to maximum value
        print(f"Warning: value exceeds the maximum for a 32-bit integer. Setting it to {MAX_VALUE}, which is the maximum.")
        value = MAX_VALUE
            

    # ================================
    # input values are valid. go ahead
    # function specifications

    # send choice byte (ASCII char: b'0', b'1', b'2', b'3'), without going to new line 
    ser.write(COMMANDS[command][0])
    # wait for C prompt "Insert value: "
    ser.read_until(b"Insert value: ")
    # write the input value
    value_str = str(value) # convert int to string
    ser.write(value_str.encode() + b'\r')



# 3. FUNCTION TO PRINT CURRENT PARAMETERS STATUS
def read_current_status(ser):
    # print current status of settable parameters
    ser.write(COMMANDS["status"][0])
    # stuff to be discarded (includes C menu)
    ser.read_until(b"Parameters are currently set to:\n")
    read_bytes = ser.read_until(b"---\n")
    read_str = read_bytes.decode(encoding="ascii", errors="replace") # "replace" replaces glitches or invalid characters with a placeholder
    print("\nParameters are currently set to:\n\n" + read_str)


# 4. FUNCTION TO PRINT TRIGGER RATE
def read_raw_rate(ser):
    # print current status of settable parameters
    ser.write(COMMANDS["rate"][0])
    
    # stuff to be discarded (includes C menu)
    ser.read_until(b"Trigger counts: ")
    read_counts_bytes = ser.read_until(b"counts\n") #" Trigger counts: %u counts\n"
    read_counts_str = read_counts_bytes.decode(encoding="ascii", errors="replace") # "replace" replaces glitches or invalid characters with a placeholder
    
    ser.read_until(b"Total time: ")
    read_tot_time_bytes = ser.read_until(b"counts [200 ns]\n") #" Total time: %u counts [200 ns]\n"
    read_tot_time_str = read_tot_time_bytes.decode(encoding="ascii", errors="replace") # "replace" replaces glitches or invalid characters with a placeholder
    
    ser.read_until(b"Live time: ")
    read_live_time_bytes = ser.read_until(b"counts [200 ns].\n") #" Live time: %u counts [200 ns].\n"
    read_live_time_str = read_live_time_bytes.decode(encoding="ascii", errors="replace") # "replace" replaces glitches or invalid characters with a placeholder
    
    counts = int(read_counts_str.split()[0])
    tot_time = int(read_tot_time_str.split()[0])*2e-7
    live_time = int(read_live_time_str.split()[0])*2e-7
    rate = counts/tot_time
    live_tot_fraction = live_time/tot_time
    
    
    print("Trigger raw counts: " + read_counts_str)
    print(f"Total time: {tot_time:.2f} s")
    print(f"Live time: {live_time:.2f} s")

    print(f"\n-- Raw trigger rate: {rate:.2f} Hz")
    print(f"-- Live time / total time : {live_tot_fraction*100:.2f} %")
    
    



# 5. MAIN
def main():
    # with loop to call the send_command function multiple times
    # open serial port with specified parameters
    with Serial(PORT, BAUDRATE, timeout=1) as ser: # timeout or it waits forever
        # loop forever
        while True:
            row = input("> ") # for interactive mode
            # break the cycle if row is q (quit)
            if row == "q":
                break
            # if row is info or read_current_status, call the respective functions, then continue asking
            if row == "info":
                info()
                continue
            if row == "status":
                read_current_status(ser)
                continue
            if row == "rate":
                read_raw_rate(ser)
                continue
            # else, split the input in (command, value_str) (2 strings)
            # check if number of inputs is not correct, then continue asking
            if len(row.split()) != 2:
                print(len(row.split()))
                print("Error: invalid number of inputs (expected 2: command value). Please try again!")
                continue
            command, value_str = row.split()[0], row.split()[1]
            # convert the input value
            value_int = int(value_str)
            # call set_value function
            set_value(ser, command, value_int)



# ===========================================================================================================================
# === main ==================================================================================================================
# ===========================================================================================================================

if __name__ == "__main__":
    # call the main() function
    main()
