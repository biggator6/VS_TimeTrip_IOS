import Combine
import CoreMIDI
import Foundation
import SwiftUI

/// A discoverable MIDI destination endpoint.
struct MIDIDestination: Identifiable, Equatable {
    let id: Int
    let endpoint: MIDIEndpointRef
    let name: String

    static func == (lhs: MIDIDestination, rhs: MIDIDestination) -> Bool {
        lhs.id == rhs.id
    }
}

/// Pad operating mode. Selects which CC pair is active.
enum PadMode: String, CaseIterable, Identifiable {
    case xy = "X-Y"
    case timeTrip = "Time Trip"

    var id: String { rawValue }

    /// CC numbers for this mode (defaults from CONTROLLERS.md).
    var ccX: UInt8 { self == .xy ? 80 : 82 }
    var ccY: UInt8 { self == .xy ? 81 : 83 }
}

final class MIDIManager: ObservableObject {
    // CoreMIDI objects
    private var client: MIDIClientRef = 0
    private var outPort: MIDIPortRef = 0

    // Selected destination + channel
    @Published var destinations: [MIDIDestination] = []
    @Published var selectedDestinationID: Int?
    @Published var channel: UInt8 = 0 // 0-based internally (MIDI channel 1–16)

    // Last-sent values to avoid flooding MIDI with duplicates
    @Published var lastSent: [UInt8: UInt8] = [:]

    var isConnected: Bool {
        selectedDestinationID != nil
            && destinations.contains(where: { $0.id == selectedDestinationID })
    }

    var selectedDestination: MIDIDestination? {
        destinations.first { $0.id == selectedDestinationID }
    }

    init() {
        setupMIDI()
        refreshDestinations()
    }

    // MARK: - CoreMIDI setup

    private func setupMIDI() {
        let clientName = "VSTouchController" as CFString
        var clientRef: MIDIClientRef = 0
        let status = MIDIClientCreate(clientName, nil, nil, &clientRef)
        if status != noErr {
            print("MIDIClientCreate error: \(status)")
            return
        }
        client = clientRef

        var portRef: MIDIPortRef = 0
        let portStatus = MIDIOutputPortCreate(client, "OutputPort" as CFString, &portRef)
        if portStatus != noErr {
            print("MIDIOutputPortCreate error: \(portStatus)")
            return
        }
        outPort = portRef
    }

    func refreshDestinations() {
        var found: [MIDIDestination] = []
        let count = MIDIGetNumberOfDestinations()
        for i in 0..<count {
            let endpoint = MIDIGetDestination(i)
            var nameRef: Unmanaged<CFString>?
            let nameStatus = MIDIObjectGetStringProperty(endpoint, kMIDIPropertyName, &nameRef)
            let name = (nameStatus == noErr)
                ? (nameRef?.takeRetainedValue() as String? ?? "Unknown")
                : "Unknown"
            found.append(MIDIDestination(id: i, endpoint: endpoint, name: name))
        }
        destinations = found
    }

    func selectDestination(_ destination: MIDIDestination?) {
        selectedDestinationID = destination?.id
    }

    // MARK: - Sending

    /// Send a Control Change message on the selected destination and channel.
    func sendCC(_ ccNumber: UInt8, value: UInt8) {
        if lastSent[ccNumber] == value { return }
        lastSent[ccNumber] = value

        guard let dest = selectedDestination else { return }

        let status: UInt8 = 0xB0 | channel
        let bytes: [UInt8] = [status, ccNumber, value]

        var packetList = MIDIPacketList()
        let packetPtr = MIDIPacketListInit(&packetList)
        _ = MIDIPacketListAdd(
            &packetList,
            MemoryLayout<MIDIPacketList>.size,
            packetPtr,
            0,
            bytes.count,
            bytes
        )

        let sendStatus = MIDISend(outPort, dest.endpoint, &packetList)
        if sendStatus != noErr {
            print("MIDISend error: \(sendStatus)")
        }
    }

    /// Send both X and Y CCs for the active pad mode.
    func sendXY(_ x: UInt8, _ y: UInt8) {
        guard let mode = currentMode else { return }
        sendCC(mode.ccX, value: x)
        sendCC(mode.ccY, value: y)
    }

    /// Send release (0) on both CCs of the active mode.
    func sendRelease() {
        guard let mode = currentMode else { return }
        sendCC(mode.ccX, value: 0)
        sendCC(mode.ccY, value: 0)
    }

    // The active mode is supplied by the UI; stored here so MIDIManager
    // can send release without the view passing it every time.
    var currentMode: PadMode? = .xy
}
