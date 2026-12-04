import SwiftUI

struct ContentView: View {
    @EnvironmentObject var midi: MIDIManager

    @State private var padX: UInt8 = 64
    @State private var padY: UInt8 = 64
    @State private var isTouching = false
    @State private var mode: PadMode = .xy

    // Debounce: only send when values actually change
    @State private var lastSentX: UInt8 = 255
    @State private var lastSentY: UInt8 = 255

    var body: some View {
        VStack(spacing: 24) {
            // Header
            VStack(spacing: 8) {
                Text("V-Synth Touch Pad")
                    .font(.title2).bold()
                Text("External Time Trip Pad Controller")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }

            // Connection
            connectionPanel

            // Pad surface
            PadSurfaceView(
                x: $padX,
                y: $padY,
                isTouching: $isTouching,
                mode: mode,
                onTouchEnded: {
                    midi.sendRelease()
                    lastSentX = 255
                    lastSentY = 255
                }
            )

            // Live values
            HStack(spacing: 32) {
                valueCard("X", value: padX, cc: mode.ccX)
                valueCard("Y", value: padY, cc: mode.ccY)
            }

            // Mode toggle
            Picker("Pad Mode", selection: $mode) {
                ForEach(PadMode.allCases) { m in
                    Text(m.rawValue).tag(m)
                }
            }
            .pickerStyle(.segmented)
            .padding(.horizontal)
            .onChange(of: mode) { newMode in
                midi.currentMode = newMode
                // Send release on old mode when switching
                midi.sendRelease()
                lastSentX = 255
                lastSentY = 255
            }

            // MIDI channel
            channelPanel

            Spacer(minLength: 0)
        }
        .padding()
        .onChange(of: padX) { newX in
            guard isTouching, newX != lastSentX else { return }
            lastSentX = newX
            midi.sendXY(newX, padY)
        }
        .onChange(of: padY) { newY in
            guard isTouching, newY != lastSentY else { return }
            lastSentY = newY
            midi.sendXY(padX, newY)
        }
        .onAppear {
            midi.currentMode = mode
        }
    }

    // MARK: - Subviews

    private var connectionPanel: some View {
        VStack(spacing: 8) {
            HStack {
                Image(systemName: midi.isConnected ? "dot.radiowaves.right" : "dot.radiowaves.left")
                    .foregroundColor(midi.isConnected ? .green : .red)
                Text(midi.isConnected ? "Connected" : "Not connected")
                    .font(.caption).bold()

                Spacer()

                Button(midi.isConnected ? "Refresh" : "Scan MIDI") {
                    midi.refreshDestinations()
                }
                .font(.caption)
                .disabled(!midi.isConnected && midi.destinations.isEmpty)
            }

            if !midi.destinations.isEmpty {
                Picker("MIDI Output", selection: Binding(
                    get: {
                        midi.destinations.firstIndex(where: { $0.id == midi.selectedDestinationID }) ?? 0
                    },
                    set: { index in
                        let dest = midi.destinations[index]
                        midi.selectDestination(dest)
                    }
                )) {
                    ForEach(Array(midi.destinations.enumerated()), id: \.element.id) { index, dest in
                        Text(dest.name).tag(index)
                    }
                }
                .pickerStyle(.menu)
                .frame(maxWidth: .infinity)
            } else {
                Text("No MIDI destinations found. Enable Bluetooth MIDI or connect a USB MIDI interface.")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)
            }
        }
        .padding()
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(.systemGray6)))
    }

    private var channelPanel: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("MIDI Channel")
                .font(.caption).bold()
                .foregroundColor(.secondary)

            Picker("", selection: $midi.channel) {
                ForEach(1...16, id: \.self) { ch in
                    Text("Channel \(ch)").tag(UInt8(ch - 1))
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity)
        }
    }

    private func valueCard(_ label: String, value: UInt8, cc: UInt8) -> some View {
        VStack(spacing: 4) {
            Text(label).font(.caption).foregroundColor(.secondary)
            Text("\(value)")
                .font(.title3).monospacedDigit().bold()
            Text("CC\(cc)")
                .font(.caption2).foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(.systemGray6)))
    }
}
