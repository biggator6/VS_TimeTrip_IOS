import SwiftUI

/// Circular XY touch surface.
/// Reports finger position as (x, y) in the range 0…127 with centre ≈ 64.
/// Time Trip mode draws the metallic V-Synth pad; X-Y mode keeps the simple look.
struct PadSurfaceView: View {
    @Binding var x: UInt8
    @Binding var y: UInt8
    @Binding var isTouching: Bool
    let mode: PadMode

    var onTouchEnded: () -> Void = {}

    @State private var touchLocation: CGPoint = .zero

    var body: some View {
        GeometryReader { geometry in
            let size = min(geometry.size.width, geometry.size.height)
            let center = CGPoint(x: geometry.size.width / 2, y: geometry.size.height / 2)
            let padRadius = size / 2 * 0.78

            ZStack {
                if mode == .timeTrip {
                    // Time Trip mode — metallic V-Synth pad look
                    // Metallic outer ring — like the V-Synth pad bezel
                    Circle()
                        .fill(
                            LinearGradient(
                                colors: [
                                    Color.white.opacity(0.5),
                                    Color.gray.opacity(0.35),
                                    Color.black.opacity(0.25)
                                ],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .frame(width: size * 0.95, height: size * 0.95)
                        .shadow(color: .black.opacity(0.35), radius: 5, x: 0, y: 3)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.2), lineWidth: 1)
                        )

                    // Inner dark circular touch surface
                    Circle()
                        .fill(
                            RadialGradient(
                                colors: [Color.white.opacity(0.12), Color.black.opacity(0.85)],
                                center: .center,
                                startRadius: 0,
                                endRadius: padRadius
                            )
                        )
                        .frame(width: size * 0.78, height: size * 0.78)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(0.10), lineWidth: 1)
                        )
                } else {
                    // X-Y mode — simple original look
                    Circle()
                        .fill(Color.black.opacity(0.15))
                        .frame(width: size * 0.9, height: size * 0.9)
                }

                // Centre crosshair (both modes)
                Path { path in
                    path.move(to: CGPoint(x: center.x - padRadius, y: center.y))
                    path.addLine(to: CGPoint(x: center.x + padRadius, y: center.y))
                    path.move(to: CGPoint(x: center.x, y: center.y - padRadius))
                    path.addLine(to: CGPoint(x: center.x, y: center.y + padRadius))
                }
                .stroke(Color.white.opacity(0.30), lineWidth: 1)

                // Finger indicator (both modes)
                if isTouching {
                    Circle()
                        .fill(mode == .timeTrip ? Color.blue.opacity(0.85) : Color.blue)
                        .frame(width: mode == .timeTrip ? 26 : 28, height: mode == .timeTrip ? 26 : 28)
                        .shadow(color: mode == .timeTrip ? .blue : .clear, radius: mode == .timeTrip ? 6 : 4)
                        .position(touchLocation)
                        .overlay(
                            Circle()
                                .stroke(Color.white.opacity(mode == .timeTrip ? 0.6 : 0), lineWidth: 1.5)
                        )
                }
            }
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        isTouching = true
                        touchLocation = value.location
                        updateValues(from: value.location, size: size, center: center)
                    }
                    .onEnded { _ in
                        isTouching = false
                        onTouchEnded()
                    }
            )
        }
        .aspectRatio(1, contentMode: .fit)
    }

    private func updateValues(from point: CGPoint, size: CGFloat, center: CGPoint) {
        let clampedX = max(0, min(size, point.x))
        let clampedY = max(0, min(size, point.y))

        // Map 0…size to 0…127.
        // X: left edge = 0, right edge = 127.
        // Y: screen y=0 is the top, so invert so bottom edge = 0, top edge = 127.
        // Bottom-left corner → (0, 0), top-right corner → (127, 127), centre ≈ 64.
        let xVal = UInt8(clampedX / size * 127)
        let yVal = UInt8(127 - clampedY / size * 127)

        x = xVal
        y = yVal
    }
}
