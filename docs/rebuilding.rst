Rebuilding Hardware and Firmware
================================

Vivado Workflow (Hardware & Export)
-------------------------------------

This section describes how to modify the FPGA logic and Block Design in Vivado,
generate the bitstream, and export the hardware platform (``main.xsa``) consumed
by Vitis.

Prerequisites
~~~~~~~~~~~~~

* Project file: ``TriggerManager.xpr``.
* Custom IP repository: ``ip_repo/register_bank_1_0/`` (source for
  ``register_bank.v`` and AXI4-Lite slave logic).
* Constraints: ``TriggerManager.srcs/constrs_1/imports/TriggerManager/Cmod-S7-25-Master.xdc``
  and ``TriggerManager.srcs/constrs_1/new/clk.xdc``.

Edit & Generate
~~~~~~~~~~~~~~~

1. Open ``TriggerManager.xpr`` in Vivado.
2. Apply any RTL changes (``main.v``, ``counter.v``, ``prescaler.v``,
   ``shaper.v``, ``time_counter.v``), constraint updates, or Block Design
   edits in ``tmbmicro.bd``. If you modified the custom IP in ``ip_repo/``,
   refresh/upgrade the IP catalog in the project before regenerating outputs.
3. Regenerate the ``tmbmicro`` HDL wrapper (right-click tmbmicro in the
   Sources panel and choose **Create HDL Wrapper**).
4. Run synthesis and implementation, then **Generate Bitstream**. You can also directly generate the bitstream-synthesis and implementation will run automatically.

Export for Vitis
~~~~~~~~~~~~~~~~

1. Export the hardware platform (*Files > Export > Export Hardware*) to ``main.xsa`` at the repository root, making
   sure to **include the bitstream** (and verify that the associated ``.mmi``
   and ``register_bank_v1_0`` driver metadata are up to date).
2. Keep ``main.xsa`` in sync with Vitis: after exporting, rebuild the
   ``platform`` component in ``TriggerManager.sdk/`` so the BSP and device
   tree artifacts match the new hardware.


Vitis Workflow (Firmware & Programming)
-----------------------------------------

This section describes how to build the MicroBlaze firmware in the Vitis unified
workspace using the hardware exported from Vivado (``main.xsa``), and how to
program either volatile memory or the non-volatile Flash on the Cmod S7 board.

Prerequisites
~~~~~~~~~~~~~

* Hardware platform exported from Vivado: ``main.xsa`` (generated **with** the
  bitstream included).
* Serial terminal configured at **115200 baud** on the board USB port.
* Optional control script: ``appo/trigger_control_reg_bank.py``.

Build the Workspace
~~~~~~~~~~~~~~~~~~~

1. Open ``TriggerManager.sdk/`` as a Vitis workspace.
2. Point the ``platform`` component to the updated ``main.xsa`` (via
   *platform > Settings > .json file*) and rebuild
   ``platform``.
3. Build the ``trigger_manager`` application component to produce
   ``trigger_manager.elf``.

Programming the Board
~~~~~~~~~~~~~~~~~~~~~

Start from *Explore > Vitis > Program device* and select the corresponding
``.mmi`` file. From there, choose one of the two workflows below.

Option A: Volatile Memory
^^^^^^^^^^^^^^^^^^^^^^^^^

Best for development and debugging. The design is lost if power is removed.

1. After selecting the ``.mmi`` file (``main.mmi``), click **Program**.
2. Open the **Serial Monitor** in Vitis on the USB port at **115200 baudrate**.
3. Run the ``trigger_manager`` application.
4. Optionally send commands from a terminal using
   ``appo/trigger_control_reg_bank.py``. Type ``info`` to take a look at the available commands.

Option B: Non-Volatile Memory (Flash)
^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^

Best for standalone operation after power cycles (no Vivado or Vitis required).

1. After selecting the ``.mmi`` file, choose ``trigger_manager.elf`` and click
   **Generate** to create ``download.bit``.
2. Open **Program Flash**, select the Flash part matching the board
   (``MX25L3273F`` type), and upload ``download.bit``.
3. Reset the board so it reloads from Flash.
4. Proceed to **Serial Monitor** (115200 baud) or
   ``appo/trigger_control_reg_bank.py`` as in Option A. Now the board is programmed forever and commands can be sent via terminal (using Python script) from whatever PC the board is connected to (remember to change the serial port in the script, if needed).


