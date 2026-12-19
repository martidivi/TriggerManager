# Trigger Manager Board

---

## Structure

```
├── .gitignore
├── LICENSE
├── README.md
│
├── TriggerManager.xpr                  # Vivado project file (file to open to work on the hardware)
├── main.xsa                            # Exported hardware platform (bitstream + HW description) used by Vitis
│
├── TriggerManager.srcs/                # ===== HARDWARE SOURCES (Vivado) =====
│   ├── constrs_1/
│   │   ├── imports/TriggerManager/
│   │   │   └── Cmod-S7-25-Master.xdc   # Pin constraints for the Digilent Cmod S7 board
│   │   ├── new/
│   │   │   └── clk.xdc                 # Clock constraints
│   └── sources_1/
│       ├── bd/tmbmicro/                # Block design of the embedded system (MicroBlaze)
│       │   ├── tmbmicro.bd             # The block design itself
│       │   ├── ip/                     # IP instances used in the BD:
│       │   │   ├── tmbmicro_microblaze_0_0/          # MicroBlaze soft CPU
│       │   │   ├── tmbmicro_dlmb_*/ ilmb_*/ lmb_bram_0/   # Local memory (data/instr LMB + BRAM)
│       │   │   ├── tmbmicro_axi_smc_0/               # AXI SmartConnect (interconnect)
│       │   │   ├── tmbmicro_axi_uartlite_0_0/        # UART for console / debug prints
│       │   │   ├── tmbmicro_mdm_1_0/                 # MicroBlaze Debug Module (JTAG debug)
│       │   │   ├── tmbmicro_clk_wiz_1_0/             # Clocking wizard
│       │   │   ├── tmbmicro_rst_clk_wiz_1_100M_0/    # Processor system reset
│       │   │   └── tmbmicro_register_bank_0_0/       # Custom AXI register bank (CPU <-> trigger logic)
│       │   └── ui/bd_25d0dcfb.ui       # BD layout (GUI only, not functional)
│       ├── imports/TriggerManager/     # Custom RTL (the actual trigger manager logic)
│       │   ├── main.v                  # Top-level module
│       │   ├── counter.v               # Counter
│       │   ├── prescaler.v             # Prescaler module
│       │   └── shaper.v                # Pulse shaper (for trigger and busy shaping)
│       └── new/
│           └── time_counter.v          # Time counter (to be used for rate measurements)
│
├── ip_repo/                            # ===== CUSTOM IP REPOSITORY =====
│   └── register_bank_1_0/              # AXI4-Lite register bank IP (software-visible control/status regs)
│       ├── component.xml               # IP-XACT descriptor (Vivado IP packager)
│       ├── hdl/
│       │   ├── register_bank.v                         # IP top-level wrapper
│       │   └── register_bank_slave_lite_v1_0_S00_AXI.v # AXI-Lite slave logic (register map lives here)
│       ├── drivers/register_bank_v1_0/ # C driver (SOURCE OF TRUTH, copied into the Vitis BSP on platform build)
│       │   ├── data/                   # .mdd/.tcl driver metadata
│       │   └── src/                    # register_bank.c/.h, selftest
│       ├── xgui/register_bank_v1_0.tcl # Vivado customization GUI
│       └── bd/bd.tcl                   # Block design integration helper
│
├── appo/
│   └── trigger_control_reg_bank.py     # Communicate with FPGA over serial port
│
└── TriggerManager.sdk/                 # ===== SOFTWARE (Vitis unified workspace) =====
    ├── platform/                       # Platform component, generated from the .xsa
    │   ├── hw/
    │   │   └── main.xsa                # Hardware export used by the platform
    │   ├── microblaze_0/               # Bare-metal BSP (headers, driver copies, CMake/Ninja build output)
    │   └── vitis-comp.json             # Platform component descriptor
    │
    └── trigger_manager/                # Application component
        ├── CMakeLists.txt              # App build definition
        ├── src/
        │   ├── triggermanager.c        # >>> MAIN APPLICATION: communicates with the hardware via register bank
        │   ├── platform.c / platform.h # UART / cache init helpers
        │   ├── lscript.ld              # Linker script (memory layout in LMB BRAM)
        │   └── app.yaml, UserConfig.cmake, ...   # Vitis app config / templates
        ├── _ide/
        │   ├── launch.json             # Debug/launch configuration
        │   └── psinit/register_bank.tcl# Init script run at launch
        └── vitis-comp.json             # App component descriptor

```



## Rebuilding

### Vivado
1. Open `TriggerManager.xpr` in Vivado to work on the hardware
2. Generate a new tmbmicro wrapper (right button)
3. Generate bitstream and export a new `main.xsa` (**including bitstream**) after any hardware change

### Vitis
1. Open `TriggerManager.sdk/` as a Vitis workspace
2. Build the `platform` component, reading the new `main.xsa` (from platform > Settings > .json file)
3. Build the `trigger_manager` application
4. Program the device from Explore > Vitis > Program device. Select .mmi file.

Now, two options:
- Program volatile memory.  If the board is disconncted, it must be programmed again

    5. After having selected .mmi file, > Program 
    6. Still in Vitis menu > Serial Monitor > USB1 port > baud rate 115200
    7. Run application
    8. Commands can also be sent via Terminal running appo/trigger_control_reg_bank.py

- Program non volatile memory

    5. After having selected .mmi file, select .elf file > Generate. This generates a download.bit file to be used to program Flash
    6. Still in Vitis menu > Program Flash > select flash type mx25L3273f... . Then upload download.bit file
    7. Now you can continue with point 6 or 8 of previous section. Remember the board needs reload (e.g. send a reset).
    8. From now on, this can work forever. Since the FPGA is programmed, it can also work **without Vivado or Vitis**.