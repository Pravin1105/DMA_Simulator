# DMA Simulator (Memory-to-Memory DMA Controller)

A synthesizable **Memory-to-Memory Direct Memory Access (DMA) Controller** designed in **Verilog HDL** and verified using **Icarus Verilog** and **GTKWave**.

The project demonstrates the complete RTL design flow including controller design, datapath implementation, register interface, memory model, simulation, waveform analysis, and self-checking verification.

---

## Features

- Memory-to-Memory DMA Transfer
- Finite State Machine (FSM) based Controller
- Configurable Source Address
- Configurable Destination Address
- Configurable Transfer Length (32-bit)
- Auto Incrementing Source & Destination Addresses
- Busy / Done Status Signals
- Synthesizable RTL
- Self-checking Testbench
- Automatic Verification Report
- Waveform Generation (VCD)
- Python Simulation Automation

---

## Project Architecture

```
                     CPU / Host
                          │
                          │ Register Writes
                          ▼
                +----------------------+
                |   DMA Registers      |
                +----------------------+
                          │
                          ▼
                +----------------------+
                |   DMA Controller     |
                |      (FSM)           |
                +----------------------+
                          │
          ┌───────────────┴───────────────┐
          ▼                               ▼
 +------------------+             +----------------+
 |   DMA Datapath   |             | Memory Model   |
 +------------------+             +----------------+
          │
          ▼
   Memory Read/Write Interface
```

---

## DMA Controller FSM

```
          +-------+
          | IDLE  |
          +---+---+
              |
          START Request
              |
              ▼
          +-------+
          | LOAD  |
          +---+---+
              |
              ▼
          +-------+
          | READ  |
          +---+---+
              |
              ▼
       +--------------+
       | CAPTURE DATA |
       +------+-------+
              |
              ▼
          +-------+
          | WRITE |
          +---+---+
              |
              ▼
          +-------+
          |UPDATE |
          +---+---+
              |
     Remaining Count > 0
         │           │
        Yes          No
         │            │
         ▼            ▼
      READ         +-------+
                   | DONE  |
                   +---+---+
                       |
                       ▼
                     IDLE
```

---

## Project Structure

```
DMA_Simulator/
│
├── rtl/
│   ├── dma_controller.v
│   ├── dma_datapath.v
│   ├── dma_registers.v
│   ├── dma_top.v
│   └── memory_model.v
│
├── tb/
│   └── dma_tb.v
│
├── waveform/
│   └── dma.vcd
│
├── logs/
│   └── dma_report.txt
│
├── sim/
│   └── dma_sim
│
├── app.py
│
└── README.md
```

---

## Register Map

| Address | Register | Description |
|----------|----------|-------------|
| 0x00 | CONTROL | Start DMA Transfer |
| 0x04 | SRC_ADDR | Source Memory Address |
| 0x08 | DST_ADDR | Destination Memory Address |
| 0x0C | LENGTH | Number of Words to Transfer |

---

## Simulation Flow

```
CPU Configures DMA

        │

        ▼

Write Source Address

        │

        ▼

Write Destination Address

        │

        ▼

Write Transfer Length

        │

        ▼

Write START

        │

        ▼

DMA Controller Starts

        │

        ▼

READ → CAPTURE → WRITE → UPDATE

        │

        ▼

Transfer Complete

        │

        ▼

DONE Asserted
```

---

## Verification

The testbench automatically verifies the DMA transfer by:

- Initializing source memory
- Clearing destination memory
- Configuring DMA registers
- Starting DMA
- Waiting for DONE
- Comparing every transferred word
- Printing PASS / FAIL report

Example:

```
DMA VERIFICATION REPORT

Transfer Length : 2048 Words

Words Verified : 2048

Errors : 0

DMA TEST PASSED
```

---

## Waveform

The simulator generates a VCD waveform that can be viewed using GTKWave.

Signals of interest include:

- Clock
- Reset
- Busy
- Done
- Source Address
- Destination Address
- Remaining Count
- Read Enable
- Write Enable
- Data Buffer

---

## Running the Simulation

Run the Python automation script:

```bash
python3 scripts/run_simulation.py
```

The script automatically:

- Cleans previous outputs
- Compiles the RTL
- Runs the simulation
- Generates the waveform
- Saves the verification report

Generated files:

```
waveform/dma.vcd
logs/dma_report.txt
```

---

## Example DMA Transfer

### Before DMA

| Source | Data | Destination | Data |
|---------|------|-------------|------|
|100|11|500|0|
|101|22|501|0|
|102|33|502|0|
|...|...|...|...|

### After DMA

| Source | Data | Destination | Data |
|---------|------|-------------|------|
|100|11|500|11|
|101|22|501|22|
|102|33|502|33|
|...|...|...|...|

---

## Tools Used

- Verilog HDL
- Icarus Verilog
- GTKWave
- Visual Studio Code
- Python 3

---

## Future Improvements

- APB Slave Interface
- Burst Mode Transfers
- Memory-to-Peripheral Transfers
- Peripheral-to-Memory Transfers
- Interrupt Generation
- Scatter-Gather DMA
- AXI4-Lite Interface
- UVM Testbench
- Functional Coverage
- Randomized Verification

---

## Author

**Pravin Kumar Mahato**

---

## License
---
