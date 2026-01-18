# INA219 Current Sensor Configuration Guide

## I2C Address Configuration

The ESP Smart Relay Board uses 12 INA219 current sensors (8 for 5V channels, 4 for 12V channels). Since these sensors share the same I2C bus, each must have a unique address.

### INA219 Address Configuration

The INA219 has two address pins (A0 and A1) that can be configured to set different I2C addresses:

| A1 | A0 | I2C Address | Used For |
|----|----|-----------|----|
| GND | GND | 0x40 | 5V Channel 1 |
| GND | VS+ | 0x41 | 5V Channel 2 |
| GND | SDA | 0x44 | 5V Channel 3 |
| GND | SCL | 0x45 | 5V Channel 4 |
| VS+ | GND | 0x46 | 5V Channel 5 |
| VS+ | VS+ | 0x47 | 5V Channel 6 |
| VS+ | SDA | 0x4A | 5V Channel 7 |
| VS+ | SCL | 0x4B | 5V Channel 8 |
| SDA | GND | 0x48 | 12V Channel 1 |
| SDA | VS+ | 0x49 | 12V Channel 2 |
| SCL | GND | 0x4C | 12V Channel 3 |
| SCL | VS+ | 0x4D | 12V Channel 4 |

### Hardware Implementation

For each INA219 sensor on the PCB:
- Connect A0 and A1 pins according to the table above
- Use 10kΩ pull-up resistors when connecting to SDA or SCL
- Ensure proper power supply filtering with 100nF ceramic capacitors

### PCB Layout Recommendations

1. **Group sensors by voltage domain**: Place 5V channel sensors together, separate from 12V sensors
2. **I2C bus routing**: Keep SDA and SCL traces short and equal length
3. **Power supply decoupling**: Add 100nF capacitor near each INA219 VCC pin
4. **Shunt resistor placement**: Use 1W, 0.1Ω shunt resistors in series with load
5. **Current path**: Ensure wide traces for high-current paths (>1mm width for power traces)

### Verification

To verify I2C addresses are correctly configured:

1. Flash the ESPHome configuration
2. Check the logs during boot:
   ```
   [i2c:028]: Found I2C device at address 0x40
   [i2c:028]: Found I2C device at address 0x41
   ... (all 12 addresses should be listed)
   ```

3. Use the I2C scan feature in ESPHome:
   ```yaml
   i2c:
     sda: GPIO21
     scl: GPIO22
     scan: true
   ```

### Troubleshooting

**Problem**: Not all sensors appear on I2C bus
- Check address pin connections
- Verify power supply to each INA219
- Check for solder bridges or shorts
- Ensure pull-up resistors on SDA/SCL (typically 4.7kΩ)

**Problem**: Multiple sensors at same address
- Double-check A0/A1 pin connections
- Verify PCB layout matches schematic

**Problem**: Inaccurate readings
- Calibrate shunt resistor value (should be exactly 0.1Ω, ±1%)
- Check for voltage drops in current path
- Ensure proper PCB trace width for current measurement

## Alternative Address Configuration

If using different INA219 breakout modules or if you need to modify addresses:

### Available Addresses (16 total):
- 0x40, 0x41, 0x44, 0x45 (A1=GND)
- 0x46, 0x47, 0x4A, 0x4B (A1=VS+)
- 0x48, 0x49, 0x4C, 0x4D (A1=SDA)
- 0x4E, 0x4F, 0x43, 0x42 (A1=SCL) - Not used in current design

Note: Only 12 addresses are needed for this design. The configuration chosen avoids conflicts and follows logical grouping.

## Current Measurement Details

### Shunt Resistor Selection

**Value**: 0.1Ω (100mΩ)
**Power Rating**: 1W minimum
**Tolerance**: ±1% for accurate measurements
**Type**: Metal film or current sense resistor

### Maximum Current Calculation

With 0.1Ω shunt and INA219's ±320mV max shunt voltage:
- Maximum measurable current: 3.2A per channel
- Resolution: ~0.8mA (with 12-bit ADC)

For higher currents:
- Use lower value shunt (e.g., 0.05Ω for 6.4A max)
- Adjust `max_current` in ESPHome configuration
- Recalculate power dissipation: P = I² × R

### Calibration

If readings are inaccurate:

1. Measure actual shunt resistance with precision multimeter
2. Update in ESPHome config:
   ```yaml
   sensor:
     - platform: ina219
       shunt_resistance: 0.098 ohm  # Use measured value
   ```

3. Verify with known load current

## PCB Design Considerations

### Kelvin Connection for Shunt Resistor

Use 4-wire (Kelvin) connection for current sense resistors:
```
    Load Current Path (wide traces)
    --------------------------------
         |                    |
    [SHUNT RESISTOR 0.1Ω]
         |                    |
    Sense+ (to INA219 IN+)   Sense- (to INA219 IN-)
    (narrow traces)          (narrow traces)
```

Benefits:
- Eliminates trace resistance from measurement
- More accurate current readings
- Better thermal stability

### Thermal Considerations

At 2A through 0.1Ω shunt:
- Power dissipation: P = I² × R = 4W
- **Important**: Use 2W or higher rated resistors
- Consider heat sinking or larger PCB copper area

### Protection

Add the following to each current sensing channel:
1. **TVS diode** across shunt for transient protection
2. **Fuse** before shunt for overcurrent protection
3. **LED indicator** to show channel active status

## Software Configuration

See `examples/esphome_config.yaml` for complete configuration with all 12 channels configured.

### Adjusting Update Intervals

Balance between responsiveness and system load:
```yaml
sensor:
  - platform: ina219
    update_interval: 1s    # Fast updates (1 Hz)
    # OR
    update_interval: 5s    # Slower updates to reduce I2C traffic
```

For 12 sensors at 1s interval:
- I2C transactions: ~12-24 per second (depending on configuration)
- ESP32 can easily handle this load

### Filtering for Stability

Use filters to smooth noisy readings:
```yaml
current:
  filters:
    - throttle_average: 10s  # Average over 10 seconds
    - sliding_window_moving_average:
        window_size: 5
        send_every: 5
```

## References

- [INA219 Datasheet (Texas Instruments)](http://www.ti.com/lit/ds/symlink/ina219.pdf)
- [ESPHome INA219 Component](https://esphome.io/components/sensor/ina219.html)
- [I2C Address Reference](https://learn.adafruit.com/i2c-addresses/the-list)
