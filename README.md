# ParkingSensor

An Arduino-based garage parking sensor. An HC-SR04 ultrasonic sensor measures the distance to a parked car and switches a relay (e.g. driving an indicator light) on when the car is within a target distance range, helping you stop in the same spot every time.

## How it works

- The sensor takes several distance readings per cycle and uses the median of the valid ones to filter out noise.
- If the median distance falls within the target range (`TARGET_MIN_CM` to `TARGET_MAX_CM`), the relay is switched on.
- Once triggered, the relay stays on for a fixed duration (`LIGHT_ON_DURATION_MS`) and then turns off automatically.
- While idle (car not detected in range), the sensor polls less frequently to save cycles.

## Hardware

- Arduino Uno
- HC-SR04 ultrasonic distance sensor
  - `TRIG_PIN`: 9
  - `ECHO_PIN`: 10
- Relay module
  - `RELAY_PIN`: 7
  - Set `RELAY_ACTIVE_LOW` in [src/main.cpp](src/main.cpp) if the relay is active-low.

## Configuration

Key parameters are defined as constants at the top of [src/main.cpp](src/main.cpp):

| Constant | Description |
| --- | --- |
| `TARGET_MIN_CM` / `TARGET_MAX_CM` | Distance range (cm) in which the relay turns on |
| `LIGHT_ON_DURATION_MS` | How long the relay stays on after triggering |
| `IDLE_POLL_INTERVAL_MS` | How often to poll when idle |
| `SAMPLE_COUNT` / `MIN_VALID_SAMPLES` | Number of samples per cycle and minimum valid samples required |

## Build & upload

This project uses [PlatformIO](https://platformio.org/).

```sh
pio run          # build
pio run -t upload  # upload to the board
pio device monitor # view serial output
```
