# Quick Start Guide

Get your ESP Smart Relay Board up and running in 30 minutes!

## What You'll Need

### Hardware
- ✓ Assembled ESP Smart Relay Board (see `docs/ASSEMBLY_GUIDE.md`)
- ✓ 5V power supply (2A minimum)
- ✓ 12V power supply (2A minimum) - if using 12V channels
- ✓ USB-to-UART adapter (for initial programming)
- ✓ Computer with USB port
- ✓ Test device (LED strip, small fan, etc.)

### Software
- ✓ Python 3.7 or newer
- ✓ ESPHome (install via pip)

## Step 1: Install ESPHome (5 minutes)

### Windows/Mac/Linux:
```bash
# Install ESPHome
pip3 install esphome

# Verify installation
esphome version
```

## Step 2: Prepare Configuration (5 minutes)

1. **Copy the example config**:
   ```bash
   cd examples/
   cp simple_config.yaml my_config.yaml
   ```

2. **Edit your WiFi credentials**:
   ```yaml
   wifi:
     ssid: "YourWiFiName"
     password: "YourWiFiPassword"
   ```

3. **Save the file**

## Step 3: Connect Hardware (5 minutes)

### Programming Connection
```
USB-UART Adapter    ESP32 Board
----------------    -----------
TX         ----->   RX (GPIO3)
RX         <-----   TX (GPIO1)
GND        ----->   GND
3.3V       ----->   3.3V (if board unpowered)
```

### Power Connection
- Connect 5V power supply to board's 5V+ and GND terminals
- **Do not connect devices yet!**

## Step 4: Flash Firmware (10 minutes)

1. **Put ESP32 in programming mode**:
   - Hold GPIO0 button (or connect GPIO0 to GND)
   - Press Reset button
   - Release GPIO0 button

2. **Flash the firmware**:
   ```bash
   esphome run my_config.yaml
   ```

3. **Select the serial port** when prompted:
   - Windows: Usually COM3, COM4, etc.
   - Mac: Usually /dev/cu.usbserial-*
   - Linux: Usually /dev/ttyUSB0

4. **Wait for upload** (takes 2-3 minutes)

5. **Watch for success message**:
   ```
   INFO Successfully uploaded program.
   INFO Starting log output from /dev/ttyUSB0
   ```

## Step 5: Verify Connection (5 minutes)

1. **Check WiFi connection** in logs:
   ```
   [wifi:469]: WiFi Connected!
   [wifi:505]: IP Address: 192.168.1.XXX
   ```

2. **Check I2C sensors** in logs:
   ```
   [i2c:028]: Found I2C device at address 0x40
   [i2c:028]: Found I2C device at address 0x41
   ```

3. **Open web interface**:
   - In browser: `http://esp-relay-simple.local`
   - Or use IP address: `http://192.168.1.XXX`

## Step 6: Test First Channel (5 minutes)

1. **Connect a test device to Channel 1**:
   ```
   5V Power ----> Relay CH1 COM
   Relay CH1 NO ----> LED Strip +
   LED Strip - ----> GND
   ```

2. **Turn on the relay**:
   - In web interface, toggle "5V Device 1" switch
   - You should hear relay click
   - LED should light up

3. **Check current reading**:
   - Look for "Device 1 Current" sensor
   - Should show actual current draw

4. **Turn off the relay**:
   - Toggle switch again
   - LED should turn off

## Success! 🎉

Your board is working! Now you can:
- Add more devices to other channels
- Expand to full 12-channel configuration
- Integrate with Home Assistant
- Set up automations

## Next Steps

### Expand to All Channels
1. Edit `my_config.yaml`
2. Add remaining relay switches (see `examples/esphome_config.yaml` for full example)
3. Add remaining current sensors
4. Re-flash: `esphome run my_config.yaml`

### Connect to Home Assistant
1. In Home Assistant, go to Settings → Devices & Services
2. Click "Add Integration"
3. Select "ESPHome"
4. Enter IP address or hostname
5. Enter API encryption key (if configured)

### Set Up Automations
Example: Turn on lights at sunset
```yaml
automation:
  - alias: "Evening Lights"
    trigger:
      - platform: sun
        event: sunset
    action:
      - service: switch.turn_on
        target:
          entity_id: switch.5v_device_1
```

## Troubleshooting

### Problem: Can't connect to WiFi
**Solution**: 
- Check WiFi credentials
- Ensure 2.4GHz network (ESP32 doesn't support 5GHz)
- Look for fallback hotspot "ESP-Relay-Setup"

### Problem: I2C sensors not found
**Solution**:
- Check power supply to INA219 chips
- Verify I2C wiring (SDA, SCL)
- Check address configuration (see `docs/INA219_CONFIGURATION.md`)

### Problem: Relay doesn't click
**Solution**:
- Check power supply voltage
- Verify GPIO connections
- Test transistor driver circuit
- Check flyback diode orientation

### Problem: Current reading is zero
**Solution**:
- Verify device is actually drawing current
- Check shunt resistor connections
- Ensure correct INA219 address
- Check device is on correct side of relay

### Problem: Upload fails
**Solution**:
- Check serial port selection
- Ensure GPIO0 is held low during upload
- Try different USB cable
- Check driver installation (Windows may need CH340 driver)

## Safety Reminders ⚠️

- ✓ Always disconnect power before making changes
- ✓ Double-check polarity before connecting devices
- ✓ Start with low-power devices (< 1A)
- ✓ Never exceed relay ratings
- ✓ Use appropriate fuses
- ✓ This board is DC ONLY (5V and 12V)
- ✓ NEVER connect to AC mains

## Getting Help

- **Documentation**: See `README.md` and files in `docs/` folder
- **GitHub Issues**: Report bugs or ask questions
- **ESPHome Community**: https://community.home-assistant.io/
- **KiCad Forums**: https://forum.kicad.info/

## Useful Commands

```bash
# Check ESPHome logs remotely (after initial flash)
esphome logs my_config.yaml

# Update firmware over WiFi (OTA)
esphome run my_config.yaml

# Validate configuration without flashing
esphome compile my_config.yaml

# Clean build files
esphome clean my_config.yaml
```

## Configuration Tips

### Restore State on Boot
```yaml
switch:
  - platform: gpio
    pin: GPIO13
    name: "5V Device 1"
    restore_mode: RESTORE_DEFAULT_OFF  # or ALWAYS_ON, ALWAYS_OFF
```

### Add Interlocking (Prevent Multiple Relays On)
```yaml
switch:
  - platform: gpio
    pin: GPIO13
    name: "Device 1"
    interlock: [device_2, device_3]
```

### Power Monitoring Alerts
```yaml
sensor:
  - platform: ina219
    address: 0x40
    power:
      name: "Device 1 Power"
      on_value_range:
        - above: 10.0  # Watts
          then:
            - logger.log: "High power consumption!"
```

## Resources

- Main README: `README.md`
- Full Configuration: `examples/esphome_config.yaml`
- Wiring Guide: `docs/WIRING_GUIDE.md`
- Assembly Guide: `docs/ASSEMBLY_GUIDE.md`
- ESPHome Docs: https://esphome.io/

---

**Happy Making!** 🔧⚡

If this guide helped you, consider contributing improvements or sharing your build!
