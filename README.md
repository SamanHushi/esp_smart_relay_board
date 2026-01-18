# ESP Smart Relay Board

A smart relay board designed with KiCad for controlling multiple low-power 5V devices and external 12V power supplies, with integrated current measurement and ESPHome support.

## Features

### Power Control
- **8x 5V Relay Channels**: Control multiple low-power devices (sensors, small motors, LED strips, etc.)
- **4x 12V Relay Channels**: Control external power supplies (decoration lights, LED strips, fans, etc.)
- **Independent Control**: Each relay channel can be controlled independently via ESPHome

### Current Monitoring
- **Per-Channel Current Sensing**: Each relay channel has an INA219 current sensor
- **Real-time Measurements**: Monitor power consumption of connected devices
- **I2C Interface**: All sensors connected via I2C bus for easy integration

### Microcontroller
- **ESP32-WROOM-32 Module**: Provides WiFi connectivity and ESPHome compatibility
- **Sufficient GPIO**: Plenty of GPIO pins for relay control and future expansion
- **OTA Updates**: Support for over-the-air firmware updates via ESPHome

## Hardware Design

### Board Specifications
- **PCB Size**: 150mm x 100mm (approximate)
- **Layers**: 2-layer PCB design
- **Power Input**: 
  - 5V DC input for low-power devices and ESP32
  - 12V DC input for high-power devices
- **Maximum Current per Channel**: 
  - 5V channels: Up to 10A (depending on relay rating)
  - 12V channels: Up to 10A (depending on relay rating)

### Key Components
1. **ESP32-WROOM-32**: Main microcontroller module
2. **Relays**: 12x SPDT relays (8 for 5V, 4 for 12V)
3. **INA219**: 12x current/power monitor ICs
4. **BC547 Transistors**: Relay driver circuits
5. **1N4007 Diodes**: Flyback protection for relay coils
6. **Terminal Blocks**: Screw terminals for easy connection

### Protection Features
- Flyback diodes on all relay coils
- Separate power domains for safety
- Fuse protection on power inputs (to be added in production version)
- TVS diodes for transient protection (to be added in production version)

## Project Structure

```
esp_smart_relay_board/
├── hardware/              # KiCad design files
│   ├── esp_smart_relay.kicad_pro   # KiCad project file
│   ├── esp_smart_relay.kicad_sch   # Schematic design
│   ├── esp_smart_relay.kicad_pcb   # PCB layout
│   └── production/                  # Manufacturing files (Gerbers, etc.)
├── docs/                  # Documentation and datasheets
├── examples/              # Example ESPHome configurations
└── README.md              # This file
```

## Getting Started

### Hardware Design

1. **Open in KiCad**:
   ```bash
   # Open the project in KiCad 7.0 or later
   kicad hardware/esp_smart_relay.kicad_pro
   ```

2. **Review the Schematic**:
   - Check component values and connections
   - Verify power supply specifications for your use case
   - Adjust current sensing resistor values if needed

3. **PCB Layout**:
   - The PCB layout is provided as a starting template
   - Component placement should be optimized for your enclosure
   - Follow good PCB design practices (power traces, ground planes, etc.)

4. **Manufacturing**:
   - Generate Gerber files from KiCad
   - Export BOM (Bill of Materials)
   - Send to PCB manufacturer (JLCPCB, PCBWay, etc.)

### Software Setup (ESPHome)

See the `examples/` directory for complete ESPHome configuration examples.

Basic configuration structure:
```yaml
esphome:
  name: smart-relay-board
  platform: ESP32
  board: esp32dev

# WiFi configuration
wifi:
  ssid: "YourSSID"
  password: "YourPassword"

# I2C for current sensors
i2c:
  sda: GPIO21
  scl: GPIO22
  scan: true

# Current sensors (one per channel)
sensor:
  - platform: ina219
    address: 0x40
    shunt_resistance: 0.1 ohm
    current:
      name: "Channel 1 Current"
    power:
      name: "Channel 1 Power"
    update_interval: 1s

# Relay controls
switch:
  - platform: gpio
    pin: GPIO13
    name: "5V Channel 1"
    id: relay_5v_1
  
  # Add more relay switches for other channels
```

## Bill of Materials (BOM)

### Main Components
| Qty | Component | Description | Notes |
|-----|-----------|-------------|-------|
| 1 | ESP32-WROOM-32 | WiFi/BLE module | Main controller |
| 8 | Relay 5V SPDT | 5V coil, 10A contacts | For 5V channels |
| 4 | Relay 12V SPDT | 12V coil, 10A contacts | For 12V channels |
| 12 | INA219 | I2C current sensor | SOIC-8 package |
| 12 | BC547 | NPN transistor | Relay drivers |
| 12 | 1N4007 | Rectifier diode | Flyback protection |
| 12 | 1kΩ resistor | 1/4W | Base resistors |
| 12 | 10kΩ resistor | 1/4W | Pull-down resistors |
| 12 | 0.1Ω shunt resistor | 1W | Current sensing |
| 20+ | 100nF capacitor | Ceramic | Decoupling |
| 6 | 10µF capacitor | Electrolytic | Power supply |
| 1 | AMS1117-3.3 | Voltage regulator | 3.3V for ESP32 |
| 1 | 7805 | Voltage regulator | Optional 5V regulation |
| - | Terminal blocks | Screw terminals | Power and device connections |
| - | Pin headers | 2.54mm pitch | ESP32 connection |

### Additional Components for Production
- Fuses (appropriate ratings for each power rail)
- TVS diodes for transient protection
- Status LEDs with current-limiting resistors
- Programming header for ESP32
- Reset and boot buttons

## Wiring Guide

### 5V Device Connections
1. Connect 5V power supply to 5V input terminal
2. Connect device positive to relay NO (Normally Open) contact
3. Connect relay COM (Common) to 5V positive
4. Connect device ground to GND terminal

### 12V Device Connections
1. Connect 12V power supply to 12V input terminal
2. Connect device positive to relay NO contact
3. Connect relay COM to 12V positive
4. Connect device ground to GND terminal

### Current Sensing
- Current sensors are automatically read via I2C
- No additional wiring required
- Configure in ESPHome configuration

## Safety Warnings

⚠️ **IMPORTANT SAFETY INFORMATION** ⚠️

- This board is designed for **DC LOW VOLTAGE ONLY** (5V and 12V)
- **DO NOT** connect to AC mains voltage
- Ensure proper current ratings for all components
- Use appropriate fuses for overcurrent protection
- Keep power domains separated
- Follow local electrical codes and regulations
- If unsure, consult a qualified electrician

## Development Status

This is the initial design version (v1.0). Before manufacturing:

### Required for Production
- [ ] Add proper power supply circuit (AC-DC conversion if needed)
- [ ] Add voltage regulators with proper filtering
- [ ] Implement protection circuits (fuses, TVS diodes)
- [ ] Add status LEDs for visual feedback
- [ ] Add pull-up resistors for I2C bus
- [ ] Optimize PCB layout and routing
- [ ] Add mounting holes to PCB
- [ ] Design proper enclosure
- [ ] Test prototype thoroughly
- [ ] Generate manufacturing files (Gerbers, drill files, BOM)

### Recommended Improvements
- Add OLED display for status information
- Include temperature sensors
- Add buzzer for alerts
- Implement emergency stop functionality
- Add SD card for data logging
- Include RTC for time-based control

## Contributing

Contributions are welcome! Please feel free to submit issues or pull requests for:
- Design improvements
- Bug fixes
- Documentation updates
- Example configurations
- Testing results

## License

This hardware design is open source. Please check the LICENSE file for details.

## Disclaimer

This design is provided as-is without any warranty. Use at your own risk. The author is not responsible for any damage to equipment or property resulting from the use of this design.

## Resources

- [ESPHome Documentation](https://esphome.io/)
- [ESP32 Datasheet](https://www.espressif.com/sites/default/files/documentation/esp32_datasheet_en.pdf)
- [INA219 Datasheet](http://www.ti.com/lit/ds/symlink/ina219.pdf)
- [KiCad Documentation](https://docs.kicad.org/)

## Contact

For questions or support, please open an issue on the GitHub repository.
