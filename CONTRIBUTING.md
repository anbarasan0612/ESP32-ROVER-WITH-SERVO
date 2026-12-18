# Contributing to Rover Cam

Thank you for your interest in contributing to **Rover Cam**!

## How to Contribute

1. Fork the repository and create a feature branch:
   ```bash
   git checkout -b feat/your-feature-name
   ```
2. Keep hardware/pinout changes clearly documented in `firmware/rovercamwithservo/rovercamwithservo.ino`, `README.md`, and `docs/wiring.md`.
3. Test your changes on an AI-Thinker ESP32-CAM (or confirm compilation via Arduino IDE / PlatformIO).
4. Open a Pull Request describing:
   - What changed and why
   - Any wiring or pinout impact
   - How you tested it (board, serial output, browser/mobile UI)

## Reporting Issues

Use the GitHub issue templates under `.github/ISSUE_TEMPLATE/` and include serial monitor logs (`115200` baud) and your wiring setup whenever reporting boot, camera, or motor issues.
