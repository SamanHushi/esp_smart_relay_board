# Assembly and Manufacturing Guide

## Overview

This guide provides step-by-step instructions for assembling the ESP Smart Relay Board. This board features 8x 5V relay channels and 4x 12V relay channels with per-channel current sensing.

## Prerequisites

### Tools Required
- Soldering iron (temperature controlled, 350°C recommended)
- Solder (lead-free or 60/40 tin-lead)
- Flush cutters
- Needle-nose pliers
- Wire strippers
- Multimeter
- Tweezers (for SMD components)
- Desoldering pump or wick (for mistakes)
- ESD-safe work area
- Magnifying glass or microscope (helpful for SMD work)

### Materials Required
See `README.md` for complete Bill of Materials (BOM)

## Assembly Steps

### Step 1: PCB Inspection
1. ✓ Inspect bare PCB for defects
2. ✓ Check all traces for shorts or breaks
3. ✓ Verify board dimensions match design (150mm x 100mm approx)
4. ✓ Confirm all mounting holes are clear

### Step 2: SMD Components (if applicable)
If using SMD INA219 sensors, install them first:

1. **Apply solder paste** to pads (use stencil if available)
2. **Place INA219 chips** (all 12 units)
   - Align pin 1 indicator with PCB marking
   - Use tweezers for precise placement
3. **Reflow** using hot air station or reflow oven
   - Temperature profile: 150°C preheat, 240°C peak
4. **Inspect** all solder joints under magnification
5. **Clean** PCB with isopropyl alcohol

#### INA219 Address Configuration
Configure A0 and A1 pins for each sensor according to table in `docs/INA219_CONFIGURATION.md`:
- Solder bridge or resistor connections as needed
- Double-check addresses to avoid conflicts

### Step 3: Through-Hole Components - Small Parts First

#### 3.1 Resistors (24 total)
Install in this order:
1. **Base resistors** (12x 1kΩ) - for transistor drivers
2. **Pull-down resistors** (12x 10kΩ) - for relay control

Orientation: Not polarized, but align for neat appearance

#### 3.2 Diodes (12 total)
1. **Flyback diodes** (12x 1N4007) - across relay coils
   - ⚠️ **IMPORTANT**: Check polarity!
   - Cathode (stripe) toward positive relay coil terminal
   - Anode toward negative relay coil terminal

#### 3.3 Ceramic Capacitors (20+ total)
1. **Decoupling capacitors** (100nF) near each IC
   - Place close to VCC pins
   - Orientation: Not polarized

### Step 4: Transistors (12 total)
1. **BC547 NPN transistors** for relay drivers
   - Check pinout: BCE (Base-Collector-Emitter)
   - Match PCB silkscreen orientation
   - Bend leads to fit PCB holes
   - Solder and trim excess

### Step 5: Voltage Regulators
1. **AMS1117-3.3** - 3.3V regulator for ESP32
   - Check pinout: VIN-GND-VOUT
   - May require heatsink for high-power applications
2. **7805** (optional) - 5V regulator if needed
   - Attach heatsink if regulating from 12V

#### Electrolytic Capacitors (6 total)
1. **10µF capacitors** at regulator input/output
   - ⚠️ **Check polarity**: Long lead = positive
   - Match silkscreen markings

### Step 6: Shunt Resistors (12 total)
1. **Current sense resistors** (0.1Ω, 1W or 2W)
   - These are critical for current measurement
   - Use Kelvin (4-wire) connection if PCB supports it
   - Ensure good solder joints (high current path)
   - Position: Between INA219 and relay

### Step 7: Relays (12 total)
1. **5V relays** (8 units)
   - Check coil voltage rating (5V)
   - Verify pin configuration matches PCB
2. **12V relays** (4 units)
   - Check coil voltage rating (12V)
   - Ensure contact rating adequate (10A minimum)

⚠️ **Important**: Verify relay pinout before soldering!
- Common relay pinouts vary by manufacturer
- Check datasheet against PCB layout

### Step 8: Terminal Blocks
Install screw terminal blocks:
1. **Power input terminals** (4 positions)
   - 5V+, GND, 12V+, GND
2. **Output terminals for each channel** (36 positions total)
   - 8x 5V channels: 3 terminals each (COM, NO, NC)
   - 4x 12V channels: 3 terminals each (COM, NO, NC)

Orientation: Wire entry from board edge (ease of access)

### Step 9: Pin Headers and Sockets
1. **ESP32 socket** (or direct solder)
   - If using socket: Install female headers
   - If direct: Skip this step, install ESP32 in Step 10
2. **Programming header** (6-pin or 4-pin)
   - Optional but recommended for debugging
3. **I2C expansion header** (optional)
   - For future additions

### Step 10: ESP32-WROOM-32 Module
**Last component to install!**

Option A: Using socket
1. Insert ESP32 into socket
2. Ensure proper alignment (antenna facing out)

Option B: Direct soldering
1. Place ESP32 on pads
2. Solder all pins carefully
3. ⚠️ Use low temperature (325°C)
4. Work quickly to avoid heat damage

### Step 11: Optional Components
1. **Status LEDs** (one per channel)
   - Add current-limiting resistors (330Ω)
   - Check LED polarity
2. **Power indicator LED** (5V and 12V rails)
3. **Buttons** (Reset, Boot)
4. **Buzzer** for audio feedback

## Post-Assembly Testing

### Visual Inspection
1. ✓ All components installed correctly
2. ✓ No solder bridges between pads/pins
3. ✓ All polarized components in correct orientation
4. ✓ Clean flux residue with isopropyl alcohol
5. ✓ Check for cold solder joints

### Continuity Tests (POWER OFF)
Use multimeter in continuity mode:

1. **Power rail checks**:
   - GND continuity across board: ✓ Should beep
   - 5V to GND: ✓ Should NOT beep (no short)
   - 12V to GND: ✓ Should NOT beep (no short)
   - 3.3V to GND: ✓ Should NOT beep (no short)

2. **Relay coils**:
   - Measure resistance: ~70-100Ω for 5V coils
   - Measure resistance: ~280-400Ω for 12V coils

3. **Current sense path**:
   - Shunt resistor: 0.1Ω (difficult to measure accurately)
   - Check for shorts around INA219

### Initial Power-Up (NO ESP32 YET!)

1. **Connect 5V power supply** (no load)
   - Measure 5V rail: Should be 4.9-5.1V
   - Measure 3.3V rail: Should be 3.2-3.4V
   - Check for excessive heat

2. **Connect 12V power supply** (no load)
   - Measure 12V rail: Should be 11.5-12.5V
   - Check for excessive heat

3. **If all voltages correct**, power off and install ESP32

### ESP32 Programming

1. **Install ESP32** into socket or solder permanently
2. **Connect USB-UART adapter**:
   ```
   Adapter    Board
   -------    -----
   TX    -->  RX (GPIO3)
   RX    <--  TX (GPIO1)
   GND   -->  GND
   ```
3. **Enter bootloader mode**:
   - Hold GPIO0 low
   - Press reset
   - Release GPIO0
4. **Flash ESPHome firmware**:
   ```bash
   esphome run esphome_config.yaml
   ```
5. **Monitor serial output** for errors

### I2C Bus Testing

1. **Check I2C scan results** in ESPHome logs
   ```
   Expected: 12 devices found
   Addresses: 0x40, 0x41, 0x44, 0x45, 0x46, 0x47, 
              0x48, 0x49, 0x4A, 0x4B, 0x4C, 0x4D
   ```
2. **If devices missing**:
   - Check INA219 power connections
   - Verify address configuration (A0/A1 pins)
   - Check SDA/SCL pull-up resistors (4.7kΩ typical)

### Relay Function Testing

Test each relay individually:

1. **Turn on relay via ESPHome**:
   ```
   switch.turn_on: relay_5v_ch1
   ```
2. **Listen for click** - relay should audibly switch
3. **Measure continuity** between COM and NO terminals
4. **Measure voltage** at NO terminal (should match rail voltage)
5. **Turn off relay** and verify NO terminal is disconnected

Repeat for all 12 channels.

### Current Sensing Verification

1. **Connect known load** (e.g., resistor or LED with known current)
2. **Turn on channel**
3. **Check current reading** in ESPHome
4. **Compare with calculation**:
   - For LED with 330Ω resistor at 5V: I ≈ 15mA
   - Verify sensor reading is close
5. **Calibrate if needed** - adjust shunt_resistance value

## Troubleshooting

### Problem: No 3.3V output
- Check AMS1117 orientation
- Verify 5V input is present
- Check for short on 3.3V rail
- Measure input/output capacitors

### Problem: Relay doesn't switch
- Check GPIO output with multimeter
- Verify transistor orientation
- Test transistor with multimeter (hFE test)
- Check relay coil voltage
- Verify flyback diode polarity

### Problem: INA219 not detected
- Check power supply (3.3V to VS pin)
- Verify I2C connections
- Check address configuration
- Test with I2C scanner tool

### Problem: Incorrect current readings
- Check shunt resistor value (should be exactly 0.1Ω)
- Verify polarity of INA219 connections
- Check for voltage drops in PCB traces
- Recalibrate shunt_resistance in ESPHome config

### Problem: ESP32 won't boot
- Check power supply (3.3V)
- Verify boot mode pins (GPIO0, GPIO2, GPIO15)
- Disconnect all relays temporarily
- Try minimal configuration (ESP32 only)

## Safety Testing

Before deploying the board:

1. ✓ **Insulation test**: Check for shorts with power off
2. ✓ **Overcurrent test**: Verify fuses blow before damage occurs
3. ✓ **Heat test**: Run at maximum load for 30 minutes
   - Check component temperatures
   - Ensure no overheating (use thermal camera if available)
4. ✓ **Load test**: Test each channel at rated current
5. ✓ **Endurance test**: Switch relays 1000 times each
6. ✓ **ESPHome stability**: Run for 24 hours with WiFi connected

## Final Assembly

1. **Mount in enclosure**:
   - Use standoffs (10mm recommended)
   - Ensure adequate ventilation
   - Label all terminals clearly
2. **Cable management**:
   - Use appropriate wire gauges
   - Strain relief on all connections
   - Color coding (red=positive, black=ground)
3. **Documentation**:
   - Label each channel
   - Note device connected to each channel
   - Record IP address and passwords

## First Deployment

1. **Start with low-power devices** (< 1A)
2. **Monitor current readings** closely
3. **Verify switching works reliably**
4. **Check WiFi connectivity**
5. **Test ESPHome automations**
6. **Gradually add more devices**

## Maintenance

### Regular Checks (Monthly)
- Inspect for dust accumulation
- Check terminal connections (tighten if loose)
- Verify relay operation
- Check current readings for anomalies

### Annual Maintenance
- Clean PCB with compressed air
- Replace any worn terminal blocks
- Test all safety features
- Update ESPHome firmware

## Production Considerations

If manufacturing multiple boards:

1. **Order PCBs** from manufacturer (upload Gerbers)
2. **Pre-programmed ESP32**: Flash before assembly
3. **Pick-and-place**: For SMD components (if automated)
4. **Reflow oven**: For SMD assembly
5. **Manual assembly**: Through-hole components
6. **Testing jig**: Automate functional testing
7. **Quality control**: Test every board before shipping

## Appendix: Recommended Suppliers

### PCB Manufacturing
- JLCPCB (China) - Low cost, good quality
- PCBWay (China) - Higher quality options
- OSH Park (USA) - Premium quality, slower

### Component Suppliers
- Digi-Key - Wide selection, fast shipping
- Mouser - Good for ICs and sensors
- LCSC - Low cost, integrated with JLCPCB
- AliExpress - Budget option (longer shipping)

### ESP32 Modules
- Espressif official distributors
- Adafruit (pre-flashed options)
- SparkFun (with breakout boards)

## Support and Resources

- GitHub Repository: [Link to repo]
- ESPHome Documentation: https://esphome.io/
- KiCad Documentation: https://docs.kicad.org/
- Community Forum: [If available]

## Revision History

- v1.0 (2026-01-18): Initial design with 8x5V + 4x12V channels

---

**Good luck with your assembly!** 

If you encounter issues not covered in this guide, please open an issue on the GitHub repository.
