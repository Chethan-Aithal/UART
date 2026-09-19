# UART Transceiver (Transmitter & Receiver) with 16x Oversampling in Verilog HDL

A modular, synthesizable **Universal Asynchronous Receiver-Transmitter (UART)** core implemented in Verilog HDL. The architecture includes an independent dual-rate **Baud Rate Generator**, a serialized **Transmitter (TX)** FSM with active busy status, and an oversampling **Receiver (RX)** FSM utilizing $16\times$ clock oversampling with center-aligned midpoint bit sampling.

---

## 1. Overview

UART is a ubiquitous asynchronous serial communication protocol used in embedded systems, microcontroller telemetry, sensor interfacing, and FPGA-to-host PC debugging. Because UART lacks a shared clock line, the receiver must establish bit synchronization using local clock division and oversampling.

This project implements a complete **UART Transceiver** configured for the industry-standard **8N1 frame format** (8 Data Bits, No Parity, 1 Stop Bit) at **9600 Baud** operating from a **50 MHz system clock**:
- **Baud Rate Generator (`Baud_generator`)**: Generates two distinct timing enable strobes: a $1\times$ baud pulse (every 5,208 clock cycles) for bit serialization in the transmitter, and a $16\times$ oversampling pulse (every 325 clock cycles) for the receiver.
- **Transmitter (`Transmitter`)**: A 4-state Finite State Machine (FSM) that frames 8-bit parallel data with a start bit (`0`) and stop bit (`1`), shifting data LSB-first onto the serial line while driving a `busy` status flag.
- **Receiver (`Receiver`)**: A 3-state oversampling FSM that validates the incoming start bit, samples each data bit at the exact electrical midpoint (sample tick 8 of 16), reassembles the parallel byte, and asserts a handshake flag `rdy` (cleared via `rdy_clr`).
- **Top-Level Loopback (`UART_topmodule`)**: Integrates the baud generator, transmitter, and receiver in an internal loopback configuration for end-to-end validation.

The entire design has been verified through behavioral simulation and RTL elaboration in **AMD Vivado**.

---

## 2. Key Architectural Features

- **Standard 8N1 Protocol Support**: 1 Start bit (`0`), 8 Data bits (LSB first), 1 Stop bit (`1`), no parity.
- **Precise 9600 Baud Clock Generation from 50 MHz**:
  - TX tick: Divides 50 MHz by 5,208 ($\approx 9600.6\text{ Baud}$, $\approx 0.006\%$ timing error).
  - RX tick: Divides 50 MHz by 325 ($\approx 153,846\text{ Hz} \approx 16 \times 9600\text{ Baud}$).
- **$16\times$ Receiver Oversampling**: Rejects false start-bit glitches and samples data bits at the ideal center of the bit window (sample counter = 8) to maximize noise margin against clock drift.
- **FSM-Controlled Handshaking**:
  - TX outputs a `busy` indicator to throttle incoming parallel bytes.
  - RX outputs a persistent `rdy` flag upon frame completion, with dedicated `rdy_clr` acknowledgment.
- **Modular Hardware Hierarchy**: Clear separation between clock generation, serialization, and deserialization.
- **Elaborated & Synthesizable RTL**: Confirmed synthesizable in AMD Vivado.

---

## 3. Repository Structure

```text
.
├── Verilog_Source_files/
│   ├── Baud_generator.v                    # Dual-rate baud rate generator (1x and 16x)
│   ├── Transmitter.v                       # 4-state UART transmitter FSM
│   ├── Receiver.v                          # 3-state 16x oversampling receiver FSM
│   ├── UART_topmodule.v                    # Top-level transceiver loopback module
│   └── UART_tb.v                           # Behavioral testbench
├── Waveforms/
│   ├── Elaborated_design .png              # Vivado RTL elaboration schematic
│   ├── Baud_Rate_generator waveform 1.png   # Baud generator overview waveform
│   ├── Baud_Rate_generator waveform 2(TX enbale at 5208 cycle).png # TX enable tick
│   ├── Baud_Rate_generator waveform 3(RX enbale at 325 cycle).png # RX 16x enable tick
│   ├── Transmitter waveform.png            # Transmitter bit-serial waveform
│   ├── Reciver waveform.png                # Receiver oversampling & midpoint sampling
│   ├── UART waveform.png                   # Top-level loopback verification (ASCII 'A', '0x55')
│   └── UART wavefrom 2.png                 # Extended simulation timeline
└── README.md                               # Project documentation
```

---

## 4. System Architecture & Interconnect

```
                             +--------------------------------------------------------------------+
                             |                           UART_topmodule                           |
                             |                                                                    |
                             |      +----------------+   tx_clk_en                                |
                             |      |                |------------+                               |
                             |      | Baud_generator |            |                               |
                             |      |      (BG)      |   rx_clk_en|                               |
                             |      |                |----+       |                               |
                             |      +----------------+    |       |                               |
                             |        ^            ^      |       |                               |
                             |        |            |      |       v                               |
                             |        | clk        | rst  |    +-------------+                    |
 [7:0] data_in ------------->|--------|------------|------|--->|             |---> busy ----------|---> busy
       wr_en   ------------->|--------|------------|------|--->| Transmitter |---> tx_temp (tx) --+
                             |        |            |      |    |    (TX)     |                    |
                             |        |            |      |    +-------------+                    |
                             |        |            |      |                                       |
                             |        |            |      v                                       |
                             |        |            |   +-------------+                            |
                             |        |            +-->|             |<---------------------------+
                             |        +--------------->|  Receiver   |
       rdy_clr ------------->|------------------------>|    (RX)     |---> rdy -------------------> rdy
                             |                         |             |---> data_out[7:0] ---------> [7:0] data_out
                             |                         +-------------+                            |
                             +--------------------------------------------------------------------+
```

### Module Breakdown

| Module | Source File | Description |
| :--- | :--- | :--- |
| `UART_topmodule` | [`Verilog_Source_files/UART_topmodule.v`](Verilog_Source_files/UART_topmodule.v) | Top-level transceiver uniting baud generation, transmission, and reception with loopback routing. |
| `Baud_generator` | [`Verilog_Source_files/Baud_generator.v`](Verilog_Source_files/Baud_generator.v) | Dual clock divider generating 1-cycle pulses for TX ($1\times$) and RX ($16\times$). |
| `Transmitter` | [`Verilog_Source_files/Transmitter.v`](Verilog_Source_files/Transmitter.v) | Serializer FSM framing parallel bytes with start/stop bits. |
| `Receiver` | [`Verilog_Source_files/Receiver.v`](Verilog_Source_files/Receiver.v) | Deserializer FSM utilizing 16-sample oversampling with midpoint sampling. |
| `UART_tb` | [`Verilog_Source_files/UART_tb.v`](Verilog_Source_files/UART_tb.v) | Behavioral testbench sending byte sequences `8'h41` and `8'h55`. |

### Top-Level Port Definitions

| Signal Name | Direction | Bit Width | Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | `1` | Master 50 MHz system clock |
| `rst` | Input | `1` | Synchronous active-high reset |
| `wr_en` | Input | `1` | Transmit write enable (loads `data_in` and triggers transmission) |
| `data_in` | Input | `8` | Parallel 8-bit data payload to transmit |
| `rdy_clr` | Input | `1` | Acknowledge strobe to clear `rdy` after reading `data_out` |
| `busy` | Output | `1` | Active-high status flag indicating transmitter is active |
| `rdy` | Output | `1` | Active-high flag indicating a valid byte has been received |
| `data_out` | Output | `8` | Parallel 8-bit data payload reconstructed by receiver |

---

## 5. Submodule Operation & Timing Principles

### 1. Baud Rate Generator (`Baud_generator`)

For a system clock of $F_{\text{clk}} = 50\text{ MHz}$ and a target baud rate of $\text{Baud} = 9600\text{ bps}$:

$$\text{TX Divider Count} = \frac{50\text{ MHz}}{9600} = 5208.33 \approx 5208\text{ cycles}$$

$$\text{RX Oversampling Count} = \frac{5208.33}{16} = 325.52 \approx 325\text{ cycles}$$

- `tx_counter` (13 bits): Counts from `0` to `5208`. When `tx_counter == 0`, `tx_enb` pulses high for 1 clock cycle ($1\times$ baud tick).
- `rx_counter` (10 bits): Counts from `0` to `325`. When `rx_counter == 0`, `rx_enb` pulses high for 1 clock cycle ($16\times$ oversampling tick).

---

### 2. Transmitter FSM (`Transmitter`)

```
               wr_en == 1
  +----------+ ----------> +-------------+
  |   IDLE   |             |    START    |
  | (tx = 1) |             |  (tx = 0)   |
  +----------+             +-------------+
       ^                          |
       | enb                      | enb
       |                          v
  +----------+ <---------- +-------------+
  |   STOP   |  index == 7 |    DATA     |
  | (tx = 1) |             | (tx = d[i]) |
  +----------+             +-------------+
```

- **`idle_state` (`2'b00`)**: `tx = 1` (marking state), `busy = 0`. When `wr_enb` asserts, `data_in` is captured into an internal register and the state transitions to `start_state`.
- **`start_state` (`2'b01`)**: On baud strobe `enb`, drives `tx <= 0` (Start bit) and transitions to `data_state`.
- **`data_state` (`2'b10`)**: On each successive `enb` strobe, shifts out `data[index]` (LSB first). An index counter tracks bits from `0` to `7`. After bit 7 is transmitted, it transitions to `stop_state`.
- **`stop_state` (`2'b11`)**: On baud strobe `enb`, drives `tx <= 1` (Stop bit) and returns to `idle_state`.
- **`busy` Flag**: Driven high (`state != idle_state`) throughout the entire 10-bit transmission window ($10 \times 5208 = 52,080$ clock cycles $\approx 520.8\ \mu\text{s}$).

---

### 3. Receiver FSM with 16x Oversampling (`Receiver`)

Operating asynchronous serial lines requires filtering noise spikes and synchronizing without an external clock:

- **`start_state` (`2'b00`)**:
  - Samples line `rx` on each `clk_en` tick ($16\times$ oversampling).
  - If `rx == 0`, increments 4-bit `sample` counter; if `rx == 1`, resets `sample <= 0`.
  - When `sample == 15` (confirming a continuous low line for a full bit period), a valid start bit is confirmed. Transitions to `data_state`.
- **`data_state` (`2'b01`)**:
  - Operates over 16 sample ticks per bit period (`sample = 0` to `15`).
  - **Midpoint Bit Capture**: At `sample == 4'h8` (the 8th sample out of 16, centered in the data eye), captures input `rx` into `temp_register[index]`:
    $$\text{temp\_register}[\text{index}] \Leftarrow \text{rx}$$
  - Increments `index`. When all 8 bits (`index == 7` and `sample == 15`) are captured, transitions to `stop_state`.
- **`stop_state` (`2'b10`)**:
  - Verifies the stop bit over 16 sample ticks.
  - At `sample == 15`, updates `data_out <= temp_register;` and asserts `rdy <= 1'b1;`.
  - Transitions back to `start_state`.
- **Handshake Clearing**: `rdy` remains high until the host CPU or testbench asserts `rdy_clr`.

---

## 6. RTL Elaboration Schematic

![Vivado Elaborated Schematic](Waveforms/Elaborated_design%20.png)
*Figure 1: Vivado elaborated schematic for `UART_topmodule`. Shows the clock divider `Baud_generator` (`BG`) generating enable strobes `tx_clk_en` and `rx_clk_en`, the `Transmitter` (`TX`) driving serial wire `tx_temp` into the `Receiver` (`RX`), and status flags `busy` and `rdy`.*

---

## 7. Behavioral Verification & Waveform Analysis

The testbench [`Verilog_Source_files/UART_tb.v`](Verilog_Source_files/UART_tb.v) runs an end-to-end loopback simulation with a 50 MHz clock (`#5 clk = ~clk`).

### 1. Baud Rate Generator Waveforms

#### TX Baud Enable Strobe (5,208-Cycle Interval)
![TX Baud Enable Waveform](Waveforms/Baud_Rate_generator%20waveform%202(TX%20enbale%20at%205208%20cycle).png)
*Figure 2: Waveform showing `tx_counter` reaching 5208, rolling over to 0, and pulsing `tx_enb` high for exactly one clock cycle ($52.08\ \mu\text{s}$ per bit).*

#### RX Oversampling Enable Strobe (325-Cycle Interval)
![RX 16x Baud Enable Waveform](Waveforms/Baud_Rate_generator%20waveform%203(RX%20enbale%20at%20325%20cycle).png)
*Figure 3: Waveform displaying `rx_counter` reaching 325 and rolling over to 0, asserting `rx_enb` for 1 clock cycle every $3.25\ \mu\text{s}$ ($16\times$ oversampling rate).*

---

### 2. Transmitter & Receiver Waveforms

#### Transmitter Serialization & FSM State Transitions
![Transmitter Waveform](Waveforms/Transmitter%20waveform.png)
*Figure 4: Detailed view of the transmitter FSM. `wr_enb` loads payload `41` (ASCII 'A'), driving `busy = 1`. The state advances from `idle (0)` to `start (1)` ($tx = 0$), through `data (2)` (serializing bits 0 to 7 on `enb` strobes), to `stop (3)` ($tx = 1$), before returning to idle. The total frame transmission duration is $520.8\ \mu\text{s}$.*

#### Receiver Oversampling & Center-Sample Data Latching
![Receiver Waveform](Waveforms/Reciver%20waveform.png)
*Figure 5: Receiver oversampling behavior. Shows `clk_en` running at $16\times$, 4-bit `sample` cycling $0$ to $15$, and midpoint sampling occurring at `sample = 8`. Upon completing the stop bit, `data_out` receives `8'h41` and `rdy` asserts.*

---

### 3. End-to-End Transceiver Loopback Waveforms

![UART End-to-End Waveform](Waveforms/UART%20waveform.png)
*Figure 6: Complete loopback simulation showing sequential transmission and reception of two distinct test bytes: `8'h41` (ASCII 'A') and `8'h55` (alternating bit pattern).*

| Time Window | Transmitted Byte | Transmitter State | Receiver Output | Handshake Events |
| :---: | :---: | :---: | :---: | :--- |
| **0 – 20 ns** | — | Reset asserted (`rst = 1`) | `dout = 00`, `rdy = 0` | System initialized |
| **20 ns – 540 $\mu\text{s}$** | `8'h41` (`8'b01000001`) | `busy = 1` for $520.8\ \mu\text{s}$ | `dout = 8'h41` at $540\ \mu\text{s}$ | `rdy` asserts high; testbench issues `rdy_clr` pulse |
| **540 $\mu\text{s}$ – 1.08 ms** | `8'h55` (`8'b01010101`) | `busy = 1` for $520.8\ \mu\text{s}$ | `dout = 8'h55` at $1.08\text{ ms}$ | `rdy` asserts high; testbench issues `rdy_clr` pulse |

---

## 8. Synthesis & Hardware Considerations

| Parameter / Feature | Specification | Engineering Impact |
| :--- | :--- | :--- |
| **System Clock Frequency** | 50.0 MHz | Base clock for baud division counters |
| **Baud Rate Accuracy** | 9600.61 Baud | $\approx 0.006\%$ error, well within the standard $\pm 2\%$ UART tolerance |
| **Transmitter Framing** | 10 bits total per byte | 1 Start + 8 Data + 1 Stop bit |
| **Sampling Mechanism** | $16\times$ oversampling | Rejects transients shorter than 15 sample periods ($48.75\ \mu\text{s}$) |
| **Loopback Routing** | Direct wire `tx_temp` | Enables full internal self-test without external pin loops |

> [!NOTE]
> Physical FPGA pin constraints (`.xdc`) were omitted from this standalone core. For board deployment, route `tx` and `rx` to the FPGA board's USB-UART bridge pins (e.g., CP2102 or FTDI chip) and bind `clk` to an onboard 50 MHz oscillator.

---

## 9. Engineering Takeaways & Best Practices

1. **Why $16\times$ Oversampling is Critical in Asynchronous Links**:
   - In asynchronous serial communication, transmitter and receiver clocks are uncorrelated and subject to crystal tolerances and thermal drift. By oversampling each incoming bit 16 times and sampling at sample tick 8, the receiver achieves the widest possible setup/hold eye margin, tolerating significant clock frequency discrepancies.
2. **False Start Bit Glitch Immunity**:
   - Noise on an idle UART line can briefly pull the signal low. The receiver's start-bit verification requirement prevents transient line spikes from falsely triggering a complete byte receive sequence.
3. **Baud Enable Pulses vs. Generated Clocks**:
   - Generating single-cycle clock enable strobes (`tx_enb`, `rx_enb`) within the primary 50 MHz clock domain maintains a **single synchronous clock domain**. This avoids multi-clock timing penalties, clock-domain crossing (CDC) hazards, and dedicated PLL/MMCM resource consumption.

---

## 10. Limitations & Future Enhancements

- **Configurable Baud Rate Parameterization**: Adding parameters for clock frequency (`CLK_FREQ`) and target baud (`BAUD_RATE`) with compile-time localparam divider calculation.
- **Hardware FIFO Buffering**: Adding transmit and receive FIFOs (e.g., $16 \times 8$ or $64 \times 8$) to decouple host CPU memory writes from the slow serial link.
- **Configurable Parity Generation & Checking**: Supporting Even, Odd, and Mark/Space parity bits.
- **Frame & Overrun Error Flags**: Adding error detection outputs indicating missing stop bits (framing error) or unread data overwritten by subsequent bytes (overrun error).

---

## 11. Tools Used

| Tool | Purpose |
| :--- | :--- |
| **Verilog HDL (IEEE 1364-2001)** | RTL implementation of UART modules and behavioral testbench |
| **AMD Vivado Design Suite** | RTL elaboration, behavioral simulation, and waveform generation |
| **Git / GitHub** | Version control and repository hosting |

---

## 12. Author

Created by **Chethan Aithal**  
*UART Transceiver Verilog HDL Project for Digital Communication Systems and FPGA Learning.*