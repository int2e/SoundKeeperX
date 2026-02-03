# SoundKeeperX

SoundKeeperX is a macOS menu bar utility that keeps audio devices active by emitting a low-level audio signal. It helps prevent speakers, DACs, and audio interfaces from going to sleep or disconnecting.

## Features
- Menu bar app with quick controls
- Multiple output selection modes (Primary / All / Digital / Analog / Custom)
- Several signal types: Open Only, Zero, Fluctuate, Sine, White, Brown, Pink
- Adjustable frequency, amplitude, and fluctuate timing
- Launch at login toggle
- Diagnostics for per-device engine status
- Built-in language switcher (English / Simplified Chinese)

## Requirements
- macOS 14+ (designed for macOS 14/15)
- Xcode 15+ (Swift 5)

## Build and Run
1. Open `SoundKeeperX.xcodeproj` in Xcode.
2. Select the `SoundKeeperX` scheme.
3. Build and Run.

## Usage
- Click the menu bar icon to enable/disable the audio keep-alive.
- Open **Settings...** to configure selection mode and signal type.
- Use **Diagnostics** to see engine status for each device.

## Settings Notes
- **Stream Type** controls the signal used to keep audio active.
- **Frequency** is used for Sine and Fluctuate.
- **On/Off/Fade** apply to Fluctuate only.
- Switching language updates all UI text immediately.

## Localization
Language resources are stored as JSON:
- `SoundKeeperX/Resources/localization_en.json`
- `SoundKeeperX/Resources/localization_zh-Hans.json`

To add a new language, create a new `localization_<code>.json` file and add it to the app bundle.

## Troubleshooting
- If the menu bar icon appears but no audio keeps alive, open **Diagnostics** to check device status.
- Some devices may require different signal types; try **Sine** or **White**.

## License
All rights reserved. Add a license file if you plan to distribute.
