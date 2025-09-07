# 🚦 Traffic Light Controller with Pedestrian Crossing (FPGA Mini Project)

This project implements a **Traffic Light Controller with Pedestrian Crossing** using **Verilog HDL**, designed for **Altera® FPGA Development Kits**.  
It is based on a **Finite State Machine (FSM)** and supports **3 traffic lights (A, B, C)** plus a **pedestrian button** for safe crossing.

The design was **embedded on an Altera FPGA board**, where:  
- **Push buttons** simulate **pedestrian crossing requests (PEDAST_SW)** and system control (`START`, `rst_n`)  
- **On-board LEDs** are used as **traffic light indicators** (Red, Yellow, Green)  

---

## 🎯 Features

- **3 traffic lights (A, B, C)** controlling Red, Yellow, Green  
- **Pedestrian crossing mode** triggered by push button (`PEDAST_SW`)  
- **Start/Reset system** controlled by board switches/buttons  
- **FSM-based design** for reliable state transitions  
- **Programmable delays**:  
  - 10 cycles for Green  
  - 2 cycles for Yellow  
- **Safe pedestrian crossing phase** (all Red for cars)  

---

## 🛠️ Inputs & Outputs

### Inputs (mapped to FPGA buttons/switches)
- `clk` → System clock (from FPGA oscillator)  
- `rst_n` → Reset (active-low push button)  
- `START` → Start system (board switch)  
- `PEDAST_SW` → Pedestrian crossing request (push button)  

### Outputs (mapped to FPGA LEDs)
- `TL_A[2:0]`, `TL_B[2:0]`, `TL_C[2:0]` → Traffic light indicators  
  - `3'b100` → Red LED  
  - `3'b010` → Yellow LED  
  - `3'b001` → Green LED  
- `count[3:0]` → Internal cycle counter (for simulation/debugging)  

---

## ⚙️ State Machine Design

The FSM uses **8 states**:

| State | Description |
|-------|-------------|
| `INITIAL` | All Red (reset condition) |
| `AG_BR_CR` | A=Green, B=Red, C=Red |
| `AY_BR_CR` | A=Yellow, B=Red, C=Red |
| `AR_BG_CR` | A=Red, B=Green, C=Red |
| `AR_BY_CR` | A=Red, B=Yellow, C=Red |
| `AR_BR_CG` | A=Red, B=Red, C=Green |
| `AR_BR_CY` | A=Red, B=Red, C=Yellow |
| `PEDASTRIAN` | Pedestrian crossing (all Red) |

---

## ⏳ Timing

- **Green phase**: 10 cycles (`DELAY_10TC`)  
- **Yellow phase**: 2 cycles (`DELAY_2TC`)  
- **Pedestrian crossing**: 10 cycles (all Red, safe to cross)  

---

## 🖼️ Example Sequence

When simulation or FPGA run starts:  

