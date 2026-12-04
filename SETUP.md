# VSTouchController — Xcode Project Setup

These source files are a complete Phase 1 prototype. To build and run:

## 1. Create the Xcode project

1. Open Xcode → **File → New → Project**
2. Choose **App** under iOS
3. Product Name: `VSTouchController`
4. Interface: **SwiftUI**
5. Language: **Swift**
6. Save it inside `/Users/mborrow/documents/vsynth-emu/IOS_companion/`

## 2. Replace the generated files

Delete the Xcode-generated `ContentView.swift` (and any `App` file) and add these files from `IOS_companion/VSTouchController/`:

- `VSTouchControllerApp.swift`
- `ContentView.swift`
- `MIDIManager.swift`
- `PadSurfaceView.swift`

Make sure all files are added to the **VSTouchController** target.

## 3. Build settings

No special entitlements are required for Bluetooth MIDI or USB MIDI on iOS. CoreMIDI is a system framework and is linked by default.

- **Deployment Target:** iOS 16.0 or later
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
VSTouchController/
├── VSTouchControllerApp.swift   # @main entry point
├── ContentView.swift            # UI: pad, connection picker, mode toggle, channel
├── MIDIManager.swift            # CoreMIDI wrapper: discovery, ports, CC send
├── PadSurfaceView.swift         # XY touch surface (0–127 mapping)
└── SETUP.md                     # this file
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
