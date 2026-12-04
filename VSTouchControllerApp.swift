import SwiftUI

@main
struct VSTouchControllerApp: App {
    @StateObject private var midi = MIDIManager()

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(midi)
        }
    }
}
