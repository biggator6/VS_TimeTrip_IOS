# VSTouchController — Xcode Project Setup

This repo holds the complete Phase 1 prototype. To build and run:

## 1. Open the project

1. Clone `https://github.com/biggator6/VS_TimeTrip_IOS`.
2. Open `VSTouchController.xcodeproj` in Xcode.
3. Under Signing & Capabilities, pick your own team if it differs from the one saved in the project.

## 2. Source files

All app sources sit at the repo root and are already members of the **VSTouchController** target.

## 3. Build settings

No special entitlements are required for Bluetooth MIDI or USB MIDI on iOS. CoreMIDI is a system framework and is linked by default.

- **Deployment Target:** iOS 17.6 or later (as set in the project)
- **Device:** iPhone or iPad (iPad recommended for the pad surface)

## 4. Run

1. Connect your iOS device or choose a simulator (CoreMIDI works on device; Bluetooth MIDI requires a physical device).
2. On your V-Synth, load a VariPhrase patch with `Vari Sw` ON.
3. Pair your iOS device to the V-Synth via Bluetooth MIDI (or connect via USB MIDI adapter).
4. Build & run.
5. In the app, select the V-Synth from the MIDI Output picker.
6. Touch the surface — CC80/81 (X-Y mode) or CC82/83 (Time Trip mode) will stream to the V-Synth.
7. Lift your finger — both CCs go to `0` (release).

## 5. Files

```
VS_TimeTrip_IOS/
├── VSTouchControllerApp.swift            # @main entry point
├── ContentView.swift                     # UI: pad, connection picker, mode toggle, channel
├── MIDIManager.swift                     # CoreMIDI wrapper: discovery, ports, CC send
├── PadSurfaceView.swift                  # XY touch surface (0–127 mapping)
├── VSTouchController-Bridging-Header.h   # Objective-C bridging header (empty for now)
├── MyApp/Assets.xcassets                 # App assets
├── VSTouchController.xcodeproj           # Xcode project
└── SETUP.md                              # this file
```

## 6. What works in Phase 1

- Bluetooth MIDI + USB MIDI output to the V-Synth
- XY touch surface → CC80/81 (X-Y) or CC82/83 (Time Trip)
- Touch release → `0` on both active CCs
- MIDI channel selection (1–16)
- Duplicate-value suppression (only sends when CC value changes)

## 7. Next (Phase 2)

- Capture SysEx from the V-Synth front panel for Pad Mode / Pad Hold
- Add SysEx sender to `MIDIManager`
- Add Pad Mode and Pad Hold switches to `ContentView`
