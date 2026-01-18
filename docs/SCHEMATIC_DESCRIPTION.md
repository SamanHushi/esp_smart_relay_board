# Schematic Diagram Description

This document describes the circuit design for the ESP Smart Relay Board with 8x 5V and 4x 12V relay channels.

## Block Diagram Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    ESP Smart Relay Board                     │
│                                                               │
│  ┌──────────────┐                                           │
│  │ Power Input  │                                           │
│  │ 5V  12V  GND │                                           │
│  └──────┬───────┘                                           │
│         │                                                     │
│    ┌────┴────┐                                              │
│    │ Voltage │                                              │
│    │Regulators│                                              │
│    │ 3.3V/5V  │                                              │
│    └────┬────┘                                              │
│         │                                                     │
│    ┌────┴─────────────────────────────────┐                │
│    │        ESP32-WROOM-32                │                │
│    │  ┌────────────────────────────────┐  │                │
│    │  │ GPIO13, 12, 14, 27, 33, 32,   │  │                │
│    │  │ 15, 4  → 5V Relay Drivers      │  │                │
│    │  │ GPIO26, 25, 17, 16             │  │                │
│    │  │        → 12V Relay Drivers      │  │                │
│    │  │ GPIO21 (SDA), GPIO22 (SCL)     │  │                │
│    │  │        → I2C Bus (INA219)       │  │                │
│    │  └────────────────────────────────┘  │                │
│    └────────────────────────────────────┬─┘                │
│                                          │                   │
│    ┌─────────────────────────────────────┴───────────────┐ │
│    │  12x Relay Driver Circuits (Transistor + Diode)     │ │
│    └─────────────────────────────────────┬───────────────┘ │
│                                          │                   │
│    ┌─────────────────────────────────────┴───────────────┐ │
│    │  12x Current Sensors (INA219) with Shunt Resistors  │ │
│    └─────────────────────────────────────┬───────────────┘ │
│                                          │                   │
│    ┌─────────────────────────────────────┴───────────────┐ │
│    │  12x Relays (8x 5V, 4x 12V)                         │ │
│    └─────────────────────────────────────┬───────────────┘ │
│                                          │                   │
│    ┌─────────────────────────────────────┴───────────────┐ │
│    │  Output Terminal Blocks (COM, NO, NC per channel)   │ │
│    └──────────────────────────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## Circuit Details

### 1. Power Supply Section

#### Input Power
```
External 5V  ──┬─── [Fuse 5A] ─── [Capacitor 100µF] ─── 5V Rail
               │
External 12V ──┼─── [Fuse 5A] ─── [Capacitor 100µF] ─── 12V Rail
               │
GND ───────────┴───────────────────────────────────── GND Rail
```

#### 3.3V Regulator (for ESP32)
```
5V Rail ───┬─── [Cap 10µF] ─── AMS1117-3.3 ─── [Cap 10µF] ─── 3.3V Rail
           │                         │
           │                        GND
           └─── [Cap 100nF]
```

### 2. ESP32 Connection

```
3.3V Rail ─── 3V3 (ESP32)
GND ───────── GND (ESP32)
5V Rail ───── VIN (ESP32, optional for onboard regulator)

I2C Bus:
  GPIO21 ─── SDA (to all INA219)
  GPIO22 ─── SCL (to all INA219)

Relay Control Pins:
  GPIO13 ─── 5V Relay 1 driver
  GPIO12 ─── 5V Relay 2 driver
  GPIO14 ─── 5V Relay 3 driver
  GPIO27 ─── 5V Relay 4 driver
  GPIO33 ─── 5V Relay 5 driver
  GPIO32 ─── 5V Relay 6 driver
  GPIO15 ─── 5V Relay 7 driver
  GPIO4  ─── 5V Relay 8 driver
  GPIO26 ─── 12V Relay 1 driver
  GPIO25 ─── 12V Relay 2 driver
  GPIO17 ─── 12V Relay 3 driver
  GPIO16 ─── 12V Relay 4 driver
```

### 3. Relay Driver Circuit (Repeated 12 times)

One driver circuit per relay:

```
                           +5V (or +12V for 12V relays)
                            |
                            |
ESP32 GPIO ──┬─[1kΩ]──────────┐
             │              B │     
             │            ┌───┴───┐
             └─[10kΩ]────┤ BC547 │────── Relay Coil (+)
                    │    └───┬───┘          │
                   GND       E│             [Diode]
                              │              │
                             GND         Relay Coil (-)
                                              │
                                             +5V (or +12V)

Diode: 1N4007 (Cathode to +V, Anode to Coil-)
```

**Component Functions:**
- **1kΩ resistor**: Limits base current to ~3mA
- **10kΩ resistor**: Pull-down, keeps relay OFF during boot
- **BC547 transistor**: NPN switch, drives relay coil
- **1N4007 diode**: Flyback protection, suppresses inductive spike

### 4. Current Sensing Circuit (Repeated 12 times)

One sensor per channel:

```
Power Rail (+5V or +12V)
    │
    ├─── INA219 IN+
    │        │
    └────────┤
             │
      [0.1Ω Shunt Resistor]
             │
    ┌────────┤
    │        │
    ├─── INA219 IN-
    │
    └─── To Relay COM terminal
         (via PCB trace)

INA219 Connections:
  VS ─── 3.3V Rail
  GND ─── GND
  SDA ─── I2C SDA (GPIO21)
  SCL ─── I2C SCL (GPIO22)
  A0 ─── Address Pin (see configuration table)
  A1 ─── Address Pin (see configuration table)
```

**I2C Address Configuration (per sensor):**

See `docs/INA219_CONFIGURATION.md` for complete address table.

Example for first 4 sensors:
- Sensor 1 (5V Ch1): A1=GND, A0=GND → 0x40
- Sensor 2 (5V Ch2): A1=GND, A0=VS+ → 0x41
- Sensor 3 (5V Ch3): A1=GND, A0=SDA → 0x44
- Sensor 4 (5V Ch4): A1=GND, A0=SCL → 0x45

### 5. Relay Contact Configuration

Each relay has three terminals:

```
Relay Contacts (SPDT):

    COM ──────┬─── (Common, connected to power rail)
              │
              │ ┌─── NO (Normally Open, connects to device)
              ├─┤
              │ └─── NC (Normally Closed, usually unused)
              │
       [Relay Contacts]

When Energized (GPIO HIGH):
  COM connected to NO
  
When De-energized (GPIO LOW):
  COM connected to NC
```

### 6. Complete Channel Circuit (Example: 5V Channel 1)

```
┌─────────────────────────────────────────────────────────────┐
│                      5V Channel 1                             │
│                                                               │
│  5V Rail ─┬─────[0.1Ω]─────┬─── Relay Coil (+)             │
│           │                 │        │                        │
│           │            INA219      [Diode]                   │
│           │          IN+ IN-        │                        │
│           │           │   │         │                        │
│           └───────────┘   └─────────┴─── Relay COM ──┐      │
│                                            │          │      │
│                                       Relay Contacts  │      │
│                                            │          │      │
│                                            NO ───────────┐   │
│                                                         │   │
│  GPIO13 ──[1kΩ]── BC547 Base                          │   │
│              │         │                                │   │
│           [10kΩ]   Collector ── (Relay Coil -)         │   │
│              │         │                                │   │
│             GND    Emitter ── GND                       │   │
│                                                         │   │
│  [Terminal Block CH1]                                   │   │
│    COM ───────────────────────────────────────────────┘   │
│    NO ─────────────────────────────────────────────────────┘
│    NC (not connected)                                      │
│                                                             │
└─────────────────────────────────────────────────────────────┘
```

### 7. I2C Bus Configuration

```
3.3V ──┬─── [4.7kΩ Pull-up] ─── SDA (GPIO21) ───┬─── INA219 #1
       │                                          ├─── INA219 #2
       └─── [4.7kΩ Pull-up] ─── SCL (GPIO22) ───┼─── ...
                                                  └─── INA219 #12

All INA219 sensors share same I2C bus.
Each has unique address via A0/A1 configuration.
```

## PCB Layout Considerations

### Layer Stack (2-layer design)
```
Top Layer (F.Cu):
- Signal routing (GPIO, I2C)
- Small traces for control signals
- Component placement (mostly top side)

Bottom Layer (B.Cu):
- Ground plane (split if needed)
- Power distribution (5V, 12V, 3.3V)
- Large traces for high current paths
```

### Critical Routing
1. **Power Traces**: ≥1.5mm width for relay coils and device power
2. **Ground**: Solid pour with stitching vias
3. **Current Sense**: Kelvin connection to shunt resistors
4. **I2C Bus**: Equal length, close to ground plane
5. **High Current**: Separate 5V and 12V power domains

### Component Placement Strategy
```
[Top View of PCB]

╔════════════════════════════════════════════════╗
║                                                ║
║  [Terminal Blocks - Power Input]              ║
║                                                ║
║  ┌──────────────┐         ┌────────────────┐ ║
║  │ ESP32 Module │         │  Regulators    │ ║
║  └──────────────┘         │  3.3V / 5V     │ ║
║                           └────────────────┘ ║
║                                                ║
║  ┌─────────────────────────────────────────┐  ║
║  │  INA219 Sensors (12x, in a row)        │  ║
║  └─────────────────────────────────────────┘  ║
║                                                ║
║  ┌─────────────────────────────────────────┐  ║
║  │  5V Relays (8x)                         │  ║
║  │  [Relay] [Relay] [Relay] [Relay]       │  ║
║  │  [Relay] [Relay] [Relay] [Relay]       │  ║
║  └─────────────────────────────────────────┘  ║
║                                                ║
║  ┌─────────────────────────────────────────┐  ║
║  │  12V Relays (4x)                        │  ║
║  │  [Relay] [Relay] [Relay] [Relay]       │  ║
║  └─────────────────────────────────────────┘  ║
║                                                ║
║  ┌─────────────────────────────────────────┐  ║
║  │  Transistor Drivers (12x, near relays) │  ║
║  └─────────────────────────────────────────┘  ║
║                                                ║
║  [Terminal Blocks - Channel Outputs]          ║
║  [CH1][CH2][CH3]...[CH12]                     ║
║                                                ║
╚════════════════════════════════════════════════╝
```

## Design Notes

### Power Budget
- ESP32: ~500mA peak (WiFi active)
- Each relay coil: 70-80mA
- INA219 sensors: ~1mA each
- Total control circuit: ~1.5A @ 5V maximum

### Thermal Considerations
- Shunt resistors: Can dissipate significant heat (I²R)
- At 3A: P = (3²) × 0.1 = 0.9W per shunt
- Use 2W rated resistors or larger PCB copper area

### EMI/EMC
- Keep I2C traces short
- Ground plane under ESP32
- Ferrite beads on power inputs (optional)
- Capacitors close to IC pins

### Protection
- Fuses on power inputs
- TVS diodes on exposed terminals (optional)
- Flyback diodes on all relay coils
- Overvoltage protection on inputs

## Bill of Materials Summary

| Category | Quantity | Notes |
|----------|----------|-------|
| ESP32-WROOM-32 | 1 | Main controller |
| Relays (5V) | 8 | SPDT, 10A rated |
| Relays (12V) | 4 | SPDT, 10A rated |
| INA219 | 12 | Current sensors |
| BC547 | 12 | NPN transistors |
| 1N4007 | 12 | Flyback diodes |
| 1kΩ resistors | 12 | Base resistors |
| 10kΩ resistors | 12 | Pull-down |
| 0.1Ω resistors | 12 | Shunt resistors (1-2W) |
| 4.7kΩ resistors | 2 | I2C pull-ups |
| 100nF capacitors | 20+ | Decoupling |
| 10µF capacitors | 6 | Power supply |
| 100µF capacitors | 2 | Power input |
| AMS1117-3.3 | 1 | 3.3V regulator |
| Terminal blocks | Many | Screw terminals |

## Testing Points

Add test points on PCB for debugging:
- TP1: 5V Rail
- TP2: 12V Rail
- TP3: 3.3V Rail
- TP4: GND
- TP5-TP16: Each relay driver output
- TP17: SDA
- TP18: SCL

## Conclusion

This design provides a robust, expandable platform for controlling multiple devices with current monitoring. The modular approach allows for easy troubleshooting and modification.

For implementation in KiCad:
1. Create schematic following these circuits
2. Assign footprints to components
3. Generate netlist
4. Import to PCB editor
5. Place components as shown
6. Route according to guidelines
7. Generate Gerber files for manufacturing

See `docs/ASSEMBLY_GUIDE.md` for assembly instructions.
