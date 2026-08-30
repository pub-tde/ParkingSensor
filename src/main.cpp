#include <Arduino.h>
#include <EEPROM.h>

// HC-SR04 pin connections
const int TRIG_PIN = 9;
const int ECHO_PIN = 10;

// Timeout for pulseIn, in microseconds (~5 m round trip)
const unsigned long ECHO_TIMEOUT_US = 30000UL;

// Speed of sound: 0.0343 cm per microsecond, divided by 2 for the round trip
const float CM_PER_US = 0.0343f / 2.0f;

const int SAMPLE_COUNT = 7;
const int MIN_VALID_SAMPLES = 3;
const unsigned long SAMPLE_GAP_MS = 20; // gap between samples within a cycle

// Relay module
const int RELAY_PIN = 7;
const bool RELAY_ACTIVE_LOW = false; // flip this if the relay/light behaves backwards

// Relay turns ON when the measured distance falls within this range.
// TARGET_MIN_CM is fixed; TARGET_MAX_CM (the "turn on" distance) can be
// re-set in the field by holding the button, and is persisted in EEPROM.
const float TARGET_MIN_CM = 8.0f;
const float DEFAULT_TARGET_MAX_CM = 15.0f;
float targetMaxCm = DEFAULT_TARGET_MAX_CM;

// Once triggered, keep the light on for this long, then force it off
const unsigned long LIGHT_ON_DURATION_MS = 30000UL; // 30 seconds

// While the light is off, only check the distance this often (saves polling)
const unsigned long IDLE_POLL_INTERVAL_MS = 3000UL; // 3 seconds

// Set button: hold for this long to capture the current distance as the
// new turn-on distance.
const int BUTTON_PIN = 12;
const unsigned long BUTTON_HOLD_MS = 3000UL;

// EEPROM location where targetMaxCm is persisted across power cycles.
const int EEPROM_TARGET_MAX_ADDR = 0;

// Forward declaration: defined below, used by checkSetButton() above loop().
float readDistanceCm();

// Drives the relay pin, accounting for active-low modules.
void setRelay(bool on) {
  int level;
  if (RELAY_ACTIVE_LOW) {
    level = on ? LOW : HIGH;
  } else {
    level = on ? HIGH : LOW;
  }
  digitalWrite(RELAY_PIN, level);
}

// Blinks the light on/off a number of times to confirm an action, then
// leaves it off.
void flashLight(int times) {
  for (int i = 0; i < times; i++) {
    setRelay(true);
    delay(200);
    setRelay(false);
    delay(200);
  }
}

// Loads the persisted turn-on distance from EEPROM, falling back to the
// default if EEPROM is uninitialized or holds an out-of-range value.
float loadTargetMaxCm() {
  float value;
  EEPROM.get(EEPROM_TARGET_MAX_ADDR, value);
  if (isnan(value) || value < TARGET_MIN_CM || value > 400.0f) {
    return DEFAULT_TARGET_MAX_CM;
  }
  return value;
}

void saveTargetMaxCm(float value) {
  EEPROM.put(EEPROM_TARGET_MAX_ADDR, value);
}

// Polls the set button. If it's held for BUTTON_HOLD_MS, captures a fresh
// distance reading, saves it as the new turn-on distance, and flashes the
// light 3 times to confirm. Blocks for as long as the button is held.
void checkSetButton() {
  if (digitalRead(BUTTON_PIN) != LOW) {
    return;
  }

  unsigned long pressStart = millis();
  bool triggered = false;

  while (digitalRead(BUTTON_PIN) == LOW) {
    if (!triggered && millis() - pressStart >= BUTTON_HOLD_MS) {
      triggered = true;

      float distanceCm = readDistanceCm();
      if (distanceCm > 0) {
        targetMaxCm = distanceCm;
        saveTargetMaxCm(targetMaxCm);

        Serial.print("New turn-on distance set: ");
        Serial.print(targetMaxCm);
        Serial.println(" cm");

        flashLight(3);
      } else {
        Serial.println("Set failed: no valid distance reading");
      }
    }
    delay(10);
  }
}

void setup() {
  Serial.begin(9600);
  pinMode(TRIG_PIN, OUTPUT);
  pinMode(ECHO_PIN, INPUT);
  digitalWrite(TRIG_PIN, LOW);

  pinMode(RELAY_PIN, OUTPUT);
  setRelay(false);

  pinMode(BUTTON_PIN, INPUT_PULLUP);
  targetMaxCm = loadTargetMaxCm();
}

// Triggers the HC-SR04 and returns the distance in cm, or -1 if the reading is invalid.
float readDistanceCm() {
  digitalWrite(TRIG_PIN, LOW);
  delayMicroseconds(2);
  digitalWrite(TRIG_PIN, HIGH);
  delayMicroseconds(10);
  digitalWrite(TRIG_PIN, LOW);

  unsigned long durationUs = pulseIn(ECHO_PIN, HIGH, ECHO_TIMEOUT_US);
  if (durationUs == 0) {
    return -1;
  }
  return durationUs * CM_PER_US;
}

void loop() {
  checkSetButton();

  float validReadings[SAMPLE_COUNT];
  int validCount = 0;

  for (int i = 0; i < SAMPLE_COUNT; i++) {
    float distanceCm = readDistanceCm();
    if (distanceCm >= 0) {
      validReadings[validCount] = distanceCm;
      validCount++;
    }
    delay(SAMPLE_GAP_MS);
  }

  if (validCount < MIN_VALID_SAMPLES) {
    setRelay(false);
    Serial.println("No reading, Relay: OFF");
    delay(IDLE_POLL_INTERVAL_MS);
    return;
  }

  // Sort the valid readings (simple insertion sort, small array)
  for (int i = 1; i < validCount; i++) {
    float key = validReadings[i];
    int j = i - 1;
    while (j >= 0 && validReadings[j] > key) {
      validReadings[j + 1] = validReadings[j];
      j--;
    }
    validReadings[j + 1] = key;
  }

  float medianCm;
  if (validCount % 2 == 1) {
    medianCm = validReadings[validCount / 2];
  } else {
    medianCm = (validReadings[validCount / 2 - 1] + validReadings[validCount / 2]) / 2.0f;
  }

  bool relayOn = medianCm >= TARGET_MIN_CM && medianCm <= targetMaxCm;

  Serial.print("Distance: ");
  Serial.print(medianCm);
  Serial.print(" cm, Relay: ");
  Serial.println(relayOn ? "ON" : "OFF");

  if (relayOn) {
    setRelay(true);
    delay(LIGHT_ON_DURATION_MS); // hold the light on, then time out
    setRelay(false);
    Serial.println("Light timeout, Relay: OFF");
  } else {
    setRelay(false);
  }

  delay(IDLE_POLL_INTERVAL_MS); // poll infrequently when idle
}
