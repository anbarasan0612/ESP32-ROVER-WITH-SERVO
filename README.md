# Rover Cam — ESP32-CAM Wi-Fi RC Rover with Servo Control

[![Build ESP32-CAM Firmware](https://github.com/<your-username>/rover-cam/actions/workflows/build.yml/badge.svg)](https://github.com/<your-username>/rover-cam/actions/workflows/build.yml)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

A self-hosted Wi-Fi RC rover built on the **AI-Thinker ESP32-CAM**, featuring live low-latency MJPEG video streaming, a mobile-friendly press-and-hold drive console, and real-time `0°–180°` servo control over a dedicated Access Point.

---

## Features

- **Live MJPEG Camera Stream:** Streams `320×240` (`QVGA`) JPEG video on port `81` (`:81/stream`) from a dedicated Core 0 FreeRTOS task (`camera-stream`), keeping Core 1 responsive for drive and servo requests.
- **Built-in Field Console Web UI:** Served directly from ESP32 flash (`PROGMEM`) on port `80`—no external internet connection or mobile app required.
- **Safety-First Drive Controls:** Press-and-hold D-pad (`forward`, `backward`, `left`, `right`, `stop`) using Pointer Events, automatically sending `stop` on release, pointer cancel, window blur, or tab switch.
- **0°–180° Servo Control:** Debounced slider (`50 Hz`, `500–2400 µs`) with a one-tap **Recenter (`90°`)** button and automatic centering on boot and page load.
- **Auto-Reconnecting Stream:** Automatically retries `:81/stream` if the video feed drops.
- **Structured Serial Telemetry:** Logs boot sequence, Wi-Fi connected client count, drive commands, servo angles, and 5-second stream FPS / bitrate stats at `115200` baud.

---

## Hardware Requirements

- **AI-Thinker ESP32-CAM** (with OV2640 camera module)
- **L298N** (or compatible) dual H-bridge motor driver (`ENA` and `ENB` jumpers installed)
- **2× or 4× DC gear motors** + rover chassis
- **1× Hobby Servo** (e.g., SG90 / MG90S) for steering or camera pan
- **Battery pack** + **5V regulated power supply** (buck converter / UBEC recommended for ESP32-CAM and servo)
- **USB-to-TTL programmer** or **ESP32-CAM-MB** adapter for flashing

---

## Wiring & Pinout

| Function | Constant | ESP32-CAM GPIO | Connection |
| --- | --- | --- | --- |
| Left Motor A | `MOTOR_LEFT_A` | **GPIO 12** | L298N `IN1` |
| Left Motor B | `MOTOR_LEFT_B` | **GPIO 13** | L298N `IN2` |
| Right Motor A | `MOTOR_RIGHT_A` | **GPIO 14** | L298N `IN3` |
| Right Motor B | `MOTOR_RIGHT_B` | **GPIO 15** | L298N `IN4` |
| Steering / Pan Servo | `SERVO_PIN` | **GPIO 16** | Servo PWM signal |

> **Important (`GPIO 12` & `GPIO 15`):** Both `GPIO 12` and `GPIO 15` are ESP32 boot-strapping pins and are shared with the onboard microSD card slot. **Do not insert an SD card**, and ensure `GPIO 12` is not pulled `HIGH` during power-on/reset. See [docs/wiring.md](docs/wiring.md) for full wiring, power distribution, and AI-Thinker camera pin mapping.

---

## Getting Started

### Option 1: Arduino IDE

1. Install the **ESP32 board package** in Arduino IDE:
   - Open **File → Preferences** and add to *Additional Boards Manager URLs*:
     ```text
     https://espressif.github.io/arduino-esp32/package_esp32_index.json
     ```
   - Open **Tools → Board → Boards Manager**, search for **esp32**, and install it.
2. Install the **ESP32Servo** library:
   - Open **Tools → Manage Libraries**, search for **`ESP32Servo`** (by Kevin Harrington / John K. Bennett), and install it.
3. Open [`firmware/rovercamwithservo/rovercamwithservo.ino`](firmware/rovercamwithservo/rovercamwithservo.ino).
4. Configure board settings under **Tools**:
   - **Board:** `AI Thinker ESP32-CAM`
   - **Partition Scheme:** `Huge APP (3MB No OTA/1MB SPIFFS)`
   - **Port:** Select your USB-to-TTL / ESP32-CAM-MB COM port
5. *(Optional)* Change `AP_SSID` and `AP_PASSWORD` (minimum 8 characters) near the top of `rovercamwithservo.ino`.
6. Put the ESP32-CAM into flashing mode (`GPIO 0` connected to `GND`), click **Upload**, then disconnect `GPIO 0` from `GND` and press **RST**.

### Option 2: PlatformIO

```bash
pio run
pio run --target upload
pio device monitor --baud 115200
```

---

## Usage

1. Power on the rover. The ESP32-CAM creates a Wi-Fi Access Point:
   - **SSID:** `Rover-Cam`
   - **Password:** `rover1234`
2. Connect your phone or laptop to the `Rover-Cam` Wi-Fi network.
3. Open a browser and navigate to:
   ```text
   http://192.168.4.1
   ```
4. Use the **Drive** pad (hold to move, release to stop) and the **Servo angle** slider (`0°–180°`).

---

## HTTP Endpoints

| Server | Method & Path | Description |
| --- | --- | --- |
| Port `80` | `GET /` | Serves the Rover Cam web console UI |
| Port `80` | `GET /drive?dir={forward\|backward\|left\|right\|stop}` | Sets motor direction |
| Port `80` | `GET /servo?angle={0..180}` | Sets servo angle in degrees |
| Port `81` | `GET /stream` | Live MJPEG stream (`multipart/x-mixed-replace`) |

See [docs/api.md](docs/api.md) for request/response details and `curl` examples.

---

## Serial Monitor Diagnostics (`115200` baud)

```text
[BOOT] Rover Cam starting
[BOOT] Motor outputs initialized and stopped
[SERVO] Attached; centered at 90 degrees
[CAMERA] Starting at QVGA 320x240, JPEG quality 18, PSRAM yes
[CAMERA] Initialized successfully
[WIFI] Access point 'Rover-Cam' started
[WIFI] Control page: http://192.168.4.1/
[WIFI] Stream: http://192.168.4.1:81/stream
[HTTP] Control server listening on port 80
[STREAM] MJPEG server listening on port 81
```

---

## Troubleshooting

- **ESP32-CAM won't boot when wired to L298N:** Check `GPIO 12` (`MOTOR_LEFT_A`). If the motor driver pulls `GPIO 12` high on power-up, boot will fail. Disconnect `GPIO 12` temporarily to verify, or check your driver board's input pull resistors.
- **Brownout detector triggered / constant resets:** Avoid powering the ESP32-CAM and motors/servo from a weak USB port or unfiltered battery rail. Use a dedicated 5V regulator (`>= 2A`) for the ESP32-CAM and servo.
- **Camera init failed (`0x...`):** Reseat the OV2640 ribbon cable firmly in the FPC connector and verify `AI Thinker ESP32-CAM` is selected.
- **Sketch too big when compiling:** Ensure **Partition Scheme** is set to `Huge APP` (already configured in `platformio.ini` and `.github/workflows/build.yml`).

---

## Repository Structure

```text
rover-cam/
├── .github/
│   ├── ISSUE_TEMPLATE/
│   │   ├── bug_report.md
│   │   └── feature_request.md
│   └── workflows/
│       └── build.yml
├── docs/
│   ├── api.md
│   └── wiring.md
├── firmware/
│   └── rovercamwithservo/
│       └── rovercamwithservo.ino
├── .gitignore
├── CONTRIBUTING.md
├── LICENSE
├── platformio.ini
└── README.md
```

---

## Credits

- Firmware & web console: **ANBARASAN.C XI A**
- License: [MIT](LICENSE)
