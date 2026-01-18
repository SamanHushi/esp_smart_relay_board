# Board Layout Diagram

This document provides a visual representation of the ESP Smart Relay Board layout to help with assembly and understanding.

## Top View - Component Layout

```
┌────────────────────────────────────────────────────────────────────────┐
│                    ESP SMART RELAY BOARD v1.0                          │
│                         150mm × 100mm                                  │
├────────────────────────────────────────────────────────────────────────┤
│                                                                         │
│  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓  │
│  ┃  POWER INPUT TERMINALS                                          ┃  │
│  ┃  [ 5V+ ]  [ GND ]  [ 12V+ ]  [ GND ]                           ┃  │
│  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛  │
│                                                                         │
│  ┌─────────────────┐    ┌──────────────────┐                         │
│  │   ESP32-WROOM   │    │   REGULATORS     │                         │
│  │      -32        │    │  AMS1117-3.3V    │                         │
│  │                 │    │  (Optional 7805) │                         │
│  │  [ANT]          │    └──────────────────┘                         │
│  └─────────────────┘                                                  │
│                                                                         │
│  ┌───────────────────────────────────────────────────────────────┐   │
│  │  INA219 CURRENT SENSORS (12×)                                 │   │
│  │  [S1][S2][S3][S4][S5][S6][S7][S8][S9][S10][S11][S12]          │   │
│  │  0x40 0x41 0x44 0x45 0x46 0x47 0x4A 0x4B 0x48 0x49 0x4C 0x4D  │   │
│  └───────────────────────────────────────────────────────────────┘   │
│                                                                         │
│  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓   │
│  ┃  5V RELAYS (8 channels)                                       ┃   │
│  ┃                                                                ┃   │
│  ┃  ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐ ┌───┐           ┃   │
│  ┃  │ R1│ │ R2│ │ R3│ │ R4│ │ R5│ │ R6│ │ R7│ │ R8│           ┃   │
│  ┃  │5V │ │5V │ │5V │ │5V │ │5V │ │5V │ │5V │ │5V │           ┃   │
│  ┃  └───┘ └───┘ └───┘ └───┘ └───┘ └───┘ └───┘ └───┘           ┃   │
│  ┃                                                                ┃   │
│  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛   │
│                                                                         │
│  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓   │
│  ┃  12V RELAYS (4 channels)                                      ┃   │
│  ┃                                                                ┃   │
│  ┃  ┌────┐ ┌────┐ ┌────┐ ┌────┐                                 ┃   │
│  ┃  │ R9 │ │R10 │ │R11 │ │R12 │                                 ┃   │
│  ┃  │12V │ │12V │ │12V │ │12V │                                 ┃   │
│  ┃  └────┘ └────┘ └────┘ └────┘                                 ┃   │
│  ┃                                                                ┃   │
│  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛   │
│                                                                         │
│  ┌──────────────────────────────────────────────────────────────┐    │
│  │  TRANSISTOR DRIVERS (12×) with Flyback Diodes                │    │
│  │  [Q1] [Q2] [Q3] [Q4] [Q5] [Q6] [Q7] [Q8] [Q9][Q10][Q11][Q12]│    │
│  └──────────────────────────────────────────────────────────────┘    │
│                                                                         │
│  ┏━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┓  │
│  ┃  OUTPUT TERMINALS (36 positions)                               ┃  │
│  ┃  CH1    CH2    CH3    CH4    CH5    CH6    CH7    CH8          ┃  │
│  ┃  C N N  C N N  C N N  C N N  C N N  C N N  C N N  C N N  (5V) ┃  │
│  ┃  O O C  O O C  O O C  O O C  O O C  O O C  O O C  O O C       ┃  │
│  ┃  M   │  M   │  M   │  M   │  M   │  M   │  M   │  M   │       ┃  │
│  ┃                                                                 ┃  │
│  ┃  CH9       CH10      CH11      CH12                            ┃  │
│  ┃  C N N     C N N     C N N     C N N                    (12V) ┃  │
│  ┃  O O C     O O C     O O C     O O C                           ┃  │
│  ┃  M   │     M   │     M   │     M   │                           ┃  │
│  ┗━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━┛  │
│                                                                         │
└────────────────────────────────────────────────────────────────────────┘
```

Legend:
- COM = Common terminal
- NO = Normally Open
- NC = Normally Closed

## Circuit Flow Diagram

### Power Distribution
```
External Supply         Regulation          Distribution
─────────────────       ──────────           ─────────────
                                             
5V Input ──┬────────────────────────────► 5V Rail ──► 5V Relays (8×)
           │                                       ──► ESP32 (via reg)
           └─► AMS1117-3.3 ──► 3.3V ──────────────► ESP32 Power
                                                    ► INA219 Sensors

12V Input ────────────────────────────────► 12V Rail ─► 12V Relays (4×)

GND ──────────────────────────────────────► GND Rail ──► All Components
```

### Control Signal Flow
```
ESP32 GPIO ──► Transistor Driver ──► Relay Coil ──► Relay Contacts ──► Device
    │                                                      │
    └──────────────────────────────────────────────────────┘
                          Feedback via current sensor
```

### Current Sensing Path
```
Power Rail ──► INA219 IN+ ──► Shunt Resistor ──► INA219 IN- ──► Relay COM
                    │                                    │
                    └─────► I2C (Measurement) ◄─────────┘
                                   │
                                   └──► ESP32 (SDA/SCL)
```

## Connection Diagram - Example Setup

### Example 1: LED Strip on 5V Channel 1
```
┌─────────────┐
│ 5V Power    │
│ Supply      │
└──┬───┬──────┘
   │   │
   │   GND ─────────────────────────────┐
   │                                    │
   5V+ ──► Board 5V Input               │
                 │                      │
           ┌─────▼──────────────┐       │
           │ Current Sensor     │       │
           │ Shunt Resistor     │       │
           │ Relay CH1          │       │
           │   COM NO  NC       │       │
           └─────┬──┬───────────┘       │
                 │  │                   │
                 │  └─► LED Strip + ────┤
                 │                      │
                 GND ◄─ LED Strip - ────┘

Control: ESP32 GPIO13 → Relay Driver → Relay Coil
Sensing: INA219 @ 0x40 monitors current flow
```

### Example 2: 12V Decoration Lights on Channel 9
```
┌─────────────┐
│ 12V Power   │
│ Supply      │
└──┬───┬──────┘
   │   │
   │   GND ─────────────────────────────┐
   │                                    │
   12V+ ──► Board 12V Input             │
                  │                     │
            ┌─────▼──────────────┐      │
            │ Current Sensor     │      │
            │ Shunt Resistor     │      │
            │ Relay CH9          │      │
            │   COM NO  NC       │      │
            └─────┬──┬───────────┘      │
                  │  │                  │
                  │  └─► Lights + ──────┤
                  │                     │
                  GND ◄─ Lights - ──────┘

Control: ESP32 GPIO26 → Relay Driver → Relay Coil
Sensing: INA219 @ 0x48 monitors current flow
```

## I2C Bus Layout
```
ESP32              Pull-ups           Sensors
─────              ────────           ───────

GPIO21 (SDA) ──┬──[4.7kΩ]──3.3V      INA219 #1  (0x40)
               │                      INA219 #2  (0x41)
               ├──────────────────────INA219 #3  (0x44)
               ├──────────────────────INA219 #4  (0x45)
               ├──────────────────────INA219 #5  (0x46)
               ├──────────────────────INA219 #6  (0x47)
               ├──────────────────────INA219 #7  (0x4A)
               ├──────────────────────INA219 #8  (0x4B)
               ├──────────────────────INA219 #9  (0x48)
               ├──────────────────────INA219 #10 (0x49)
               ├──────────────────────INA219 #11 (0x4C)
               └──────────────────────INA219 #12 (0x4D)

GPIO22 (SCL) ──┬──[4.7kΩ]──3.3V
               │
               └──────────────────────(All sensors share SCL)
```

## PCB Layers View

### Top Copper Layer (F.Cu)
- Component placement
- Signal routing (GPIO traces)
- Small control traces
- Decoupling capacitors near ICs

### Bottom Copper Layer (B.Cu)
- Ground plane (primary)
- Power distribution traces (5V, 12V, 3.3V)
- Wide traces for high current
- Return paths for current sensing

## Safety Zones

```
┌──────────────────────────────────┐
│  HIGH VOLTAGE ZONE (12V)         │ ← Keep separated
│  - 12V power traces              │
│  - 12V relay contacts            │
└──────────────────────────────────┘

┌──────────────────────────────────┐
│  MEDIUM VOLTAGE ZONE (5V)        │
│  - 5V power traces               │
│  - 5V relay contacts             │
└──────────────────────────────────┘

┌──────────────────────────────────┐
│  LOW VOLTAGE ZONE (3.3V)         │
│  - ESP32 signals                 │
│  - I2C bus                       │
│  - Sensor power                  │
└──────────────────────────────────┘
```

## Mounting Holes (4×)
```
┌────────────────────────────────┐
│ ○                            ○ │  ← M3 mounting holes
│                                │
│                                │
│     [Board Components]         │
│                                │
│                                │
│ ○                            ○ │
└────────────────────────────────┘
```

Recommended standoff height: 10mm

## Legend

### Symbols Used
- ━ Heavy line = Power traces
- ─ Light line = Signal traces
- ┌─┐ Box = Component or block
- [X] = Terminal or connector
- → = Signal/power direction
- ○ = Mounting hole
- ◄ = Return path

### Component Abbreviations
- ESP32 = ESP32-WROOM-32 module
- INA219 = Current sensor IC
- R = Relay
- Q = Transistor (BC547)
- S = Sensor
- CH = Channel
- COM = Common (relay terminal)
- NO = Normally Open (relay terminal)
- NC = Normally Closed (relay terminal)

## Scale Reference
This is a conceptual diagram. Actual PCB dimensions:
- Width: ~150mm
- Height: ~100mm
- Total area: ~15,000 mm²

## Notes for Assembly
1. Install components from smallest to largest
2. Start with SMD components (INA219) if applicable
3. Add through-hole resistors and diodes
4. Install transistors with correct orientation
5. Install relays (check pinout!)
6. Add terminal blocks last
7. Install ESP32 module after testing

See `docs/ASSEMBLY_GUIDE.md` for detailed instructions.
