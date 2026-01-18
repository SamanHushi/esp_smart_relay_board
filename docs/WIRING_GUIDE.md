# GPIO Pin Assignment and Wiring Guide

## ESP32 GPIO Pin Assignments

### Relay Control Pins (12 total)

#### 5V Relay Channels (8 channels)
| Channel | GPIO Pin | Description | Notes |
|---------|----------|-------------|-------|
| 5V Ch1 | GPIO13 | 5V Relay 1 Control | Safe pin, no boot constraints |
| 5V Ch2 | GPIO12 | 5V Relay 2 Control | Must be LOW during boot if using 3.3V flash |
| 5V Ch3 | GPIO14 | 5V Relay 3 Control | Safe pin |
| 5V Ch4 | GPIO27 | 5V Relay 4 Control | Safe pin |
| 5V Ch5 | GPIO33 | 5V Relay 5 Control | Safe pin |
| 5V Ch6 | GPIO32 | 5V Relay 6 Control | Safe pin |
| 5V Ch7 | GPIO15 | 5V Relay 7 Control | Must be LOW during boot, has pull-up |
| 5V Ch8 | GPIO4 | 5V Relay 8 Control | Safe pin |

#### 12V Relay Channels (4 channels)
| Channel | GPIO Pin | Description | Notes |
|---------|----------|-------------|-------|
| 12V Ch1 | GPIO26 | 12V Relay 1 Control | Safe pin |
| 12V Ch2 | GPIO25 | 12V Relay 2 Control | Safe pin |
| 12V Ch3 | GPIO17 | 12V Relay 3 Control | Safe pin |
| 12V Ch4 | GPIO16 | 12V Relay 4 Control | Safe pin |

### I2C Communication
| Function | GPIO Pin | Description |
|----------|----------|-------------|
| SDA | GPIO21 | I2C Data Line (all 12 INA219 sensors) |
| SCL | GPIO22 | I2C Clock Line (all 12 INA219 sensors) |

### Reserved/Special Pins
| Pin | Function | Notes |
|-----|----------|-------|
| GPIO0 | Boot Mode | Pull LOW to enter flash mode |
| GPIO1 | UART TX | Used for programming/debugging |
| GPIO2 | Built-in LED | Status indicator, must be LOW during boot |
| GPIO3 | UART RX | Used for programming/debugging |
| GPIO5 | Available | Can be used for future expansion |
| GPIO6-11 | Flash | Connected to internal flash, DO NOT USE |
| GPIO18 | Available | Can be used for SPI/expansion |
| GPIO19 | Available | Can be used for SPI/expansion |
| GPIO23 | Available | Can be used for SPI/expansion |
| GPIO34-39 | Input Only | Can be used for buttons/sensors |

## Relay Driver Circuit

Each relay is controlled through a transistor driver circuit:

```
ESP32 GPIO --> [1kΩ] --> Transistor Base (BC547)
                           |
                       Collector --> Relay Coil (+)
                           |
                       Emitter --> GND

Relay Coil (-) --> +5V or +12V (depending on relay)
Flyback Diode (1N4007) across relay coil
```

### Component Values
- Base resistor: 1kΩ (limits base current to ~3mA)
- Pull-down resistor: 10kΩ (optional, keeps relay off during boot)
- Flyback diode: 1N4007 or similar (protects transistor from back EMF)
- Transistor: BC547 or similar NPN (can handle 100mA, relay coils typically use 70-80mA)

## Terminal Block Connections

### Power Input Terminals
```
Terminal Block 1 (Power Input):
[+5V] [GND] [+12V] [GND]
  |     |     |      |
  |     |     |      +-- 12V Ground
  |     |     +--------- 12V Input (for 12V relays and devices)
  |     +--------------- Common Ground
  +-------------------- 5V Input (for 5V relays, devices, and ESP32)
```

### 5V Device Output Terminals (8 channels)
Each 5V channel has 3 terminals:
```
Channel Layout: [COM] [NO] [NC]
- COM: Common (connect to +5V power)
- NO: Normally Open (connect to device positive)
- NC: Normally Closed (optional, unused in most applications)
```

Example connection for Channel 1:
```
5V Power --> Relay COM
Relay NO --> Device Positive
Device Ground --> GND
```

### 12V Device Output Terminals (4 channels)
Each 12V channel has 3 terminals:
```
Channel Layout: [COM] [NO] [NC]
- COM: Common (connect to +12V power)
- NO: Normally Open (connect to device positive)
- NC: Normally Closed (optional)
```

Example connection for Channel 1:
```
12V Power --> Relay COM
Relay NO --> Device Positive (e.g., LED strip, decoration lights)
Device Ground --> GND
```

## Current Sensing Path

For each channel, current flows through:
```
Power Supply --> INA219 IN+ --> Shunt Resistor --> INA219 IN- --> Relay COM
```

This allows the INA219 to measure current consumption of each device.

## Wiring Examples

### Example 1: Connecting a 5V LED Strip (Channel 1)
```
1. Connect 5V power supply:
   - 5V+ to board's 5V terminal
   - GND to board's GND terminal

2. Connect LED strip:
   - LED Strip + to 5V Channel 1 NO terminal
   - LED Strip - to GND terminal

3. Control via ESPHome:
   - Turn on: switch.turn_on: relay_5v_ch1
   - Monitor current: sensor.current_5v_ch1
```

### Example 2: Connecting 12V Decoration Lights (12V Channel 1)
```
1. Connect 12V power supply:
   - 12V+ to board's 12V terminal
   - GND to board's GND terminal

2. Connect lights:
   - Lights + to 12V Channel 1 NO terminal
   - Lights - to GND terminal

3. Control via ESPHome:
   - Turn on: switch.turn_on: relay_12v_ch1
   - Monitor power: sensor.power_12v_ch1
```

### Example 3: Multiple Devices on Different Channels
```
5V Channels:
- Ch1: LED Strip 1 (2A)
- Ch2: LED Strip 2 (1.5A)
- Ch3: USB Fan (0.5A)
- Ch4: Small water pump (1A)
- Ch5: Sensor array (0.3A)
- Ch6: Small motor (1.2A)
- Ch7: LED indicators (0.1A)
- Ch8: Arduino board (0.5A)

12V Channels:
- Ch1: LED strip (3A)
- Ch2: Decoration lights (2A)
- Ch3: 12V fan (0.8A)
- Ch4: 12V water pump (2.5A)

Total: Monitor via "Total Power Consumption" sensor
```

## Safety Considerations

### Wire Gauge Selection
Based on current ratings:
```
Current Rating | Min Wire Gauge (AWG) | Notes
---------------|---------------------|-------
0-2A           | 22 AWG             | Small devices
2-5A           | 18 AWG             | Medium devices
5-10A          | 14 AWG             | High current devices
```

### Fuse Protection
Add fuses to protect each power rail:
```
5V Rail:  5A or 10A fuse (depending on total load)
12V Rail: 5A or 10A fuse (depending on total load)
Each Channel: Optional 3A fuse for individual protection
```

### Maximum Load Calculations

Per channel maximum (depends on relay rating):
- Typical relay rating: 10A at 250VAC or 28VDC
- Recommended maximum for DC: 8A continuous
- PCB trace maximum: Depends on trace width (typically 2-3A for 1mm trace)

**Important**: Do not exceed the relay's DC voltage/current ratings!

### Precautions
1. ⚠️ **Never connect AC voltage** - This board is DC only
2. ⚠️ **Check polarity** - Reverse polarity can damage devices
3. ⚠️ **Use appropriate fuses** - Protect against shorts and overloads
4. ⚠️ **Verify voltage** - Double-check 5V vs 12V before connecting
5. ⚠️ **Heat management** - Ensure adequate cooling for high-current channels
6. ⚠️ **Inductive loads** - Flyback diodes are essential for motors/solenoids

## Programming and Initial Setup

### Programming Header
Connect USB-UART adapter:
```
Adapter    ESP32
-------    -----
TX    -->  RX (GPIO3)
RX    <--  TX (GPIO1)
GND   -->  GND
3.3V  -->  3.3V (optional, if not powered)
```

### Boot Mode
To enter programming mode:
1. Hold GPIO0 button
2. Press and release EN (reset) button
3. Release GPIO0 button
4. Flash firmware

### First Boot Checklist
1. ✓ Power LED illuminates
2. ✓ ESP32 boots and connects to WiFi
3. ✓ All 12 I2C addresses detected
4. ✓ All relays respond to commands
5. ✓ Current sensors read zero (no load)
6. ✓ Test each channel with small load
7. ✓ Verify current measurements are accurate

## Expansion Options

### Available Pins for Future Use
- GPIO5: General purpose I/O
- GPIO18, 19, 23: SPI interface (for SD card, displays, etc.)
- GPIO34, 35, 36, 39: Analog input only (for sensors)

### Possible Additions
1. **OLED Display**: Use I2C (share with INA219)
2. **Temperature Sensors**: Use spare GPIO or I2C
3. **Buzzer/Alarm**: Use GPIO5 with PWM
4. **Physical Buttons**: Use input-only GPIOs (34-39)
5. **SD Card Logging**: Use SPI pins (18, 19, 23, 5)
6. **External RTC**: Use I2C bus

## Troubleshooting

### Relay Not Switching
- Check GPIO connection
- Verify transistor orientation
- Test transistor with multimeter
- Check relay coil voltage (should be 5V or 12V)
- Verify flyback diode is not shorted

### Current Reading Zero
- Check INA219 power supply
- Verify I2C address configuration
- Test I2C bus with scan
- Check shunt resistor connections
- Verify correct polarity (IN+ and IN-)

### ESP32 Won't Boot
- Check GPIO0, GPIO2, GPIO12, GPIO15 states during boot
- Disconnect relays temporarily
- Verify power supply (3.3V stable)
- Check for shorts on PCB

### Incorrect Current Readings
- Calibrate shunt resistor value
- Check for voltage drops in traces
- Verify Kelvin connection
- Check for electromagnetic interference
- Update ESPHome configuration with actual shunt value

## Reference Documents

- See `INA219_CONFIGURATION.md` for detailed current sensor setup
- See `README.md` for project overview and specifications
- See `examples/esphome_config.yaml` for complete software configuration
