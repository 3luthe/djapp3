import SwiftUI

struct FilterSlider: View {
    @Binding var filterPosition: Float   // 0...1
    @Binding var filterResonance: Float
    let deckColor: Color

    @State private var isDragging = false

    private let trackHeight: CGFloat = 8
    private let thumbSize: CGFloat = 16

    var body: some View {
        VStack(spacing: 8) {
            Text(filterModeText)
                .font(.caption)
                .foregroundColor(.white)
                .fontWeight(.bold)
                .padding(.horizontal, 8)
                .padding(.vertical, 4)
                .background(deckColor.opacity(0.3))
                .cornerRadius(4)

            // Inset the whole interactive area by half the thumb
            // Now the track visually ends where the thumb center can reach
            GeometryReader { geo in
                let W = geo.size.width
                let clamped = max(0, min(1, CGFloat(filterPosition)))
                let x = clamped * W                     // thumb center in inset space

                ZStack {
                    // track fills the inset width
                    RoundedRectangle(cornerRadius: trackHeight / 2)
                        .fill(Color.gray.opacity(0.2))
                        .frame(height: trackHeight)

                    // center marker
                    Rectangle()
                        .fill(Color.white.opacity(0.7))
                        .frame(width: 1, height: trackHeight + 4)
                        .position(x: W / 2, y: geo.size.height / 2)

                    // thumb
                    Circle()
                        .fill(thumbColor)
                        .frame(width: thumbSize, height: thumbSize)
                        .position(x: x, y: geo.size.height / 2)
                        .scaleEffect(isDragging ? 1.15 : 1.0)
                        .shadow(color: .black.opacity(0.2), radius: 3, x: 0, y: 1)
                        .animation(.easeInOut(duration: 0.15), value: isDragging)
                }
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 0)
                        .onChanged { g in
                            if !isDragging { isDragging = true }
                            // Account for thumb radius to keep it within track bounds
                            let thumbRadius = thumbSize / 2
                            let minX = thumbRadius
                            let maxX = W - thumbRadius
                            let clampedX = max(minX, min(maxX, g.location.x))
                            let value = (clampedX - minX) / max(maxX - minX, 1)
                            filterPosition = Float(value)
                        }
                        .onEnded { _ in
                            isDragging = false
                        }
                )
                .clipped()
            }
            // inset by half the thumb so the visible track length matches the travel
            .padding(.horizontal, thumbSize / 2)
            .frame(height: max(trackHeight, thumbSize))

            Text(frequencyDisplay)
                .font(.caption2)
                .foregroundColor(deckColor)
                .fontWeight(.bold)
        }
    }

    private var filterModeText: String {
        if filterPosition <= 0.4 { return "LPF" }
        else if filterPosition >= 0.6 { return "HPF" }
        else { return "BYPASS" }
    }

    private var thumbColor: Color {
        if filterPosition > 0.4 && filterPosition < 0.6 { return .white }
        else { return .green }
    }

    private var frequencyDisplay: String {
        let p = filterPosition
        let logMin = log10(30.0)
        let logMax = log10(18_000.0)
        if p < 0.5 {
            let t = Double(p) * 2.0
            let logF = logMin + (logMax - logMin) * t
            return "\(Int(pow(10.0, logF)))"
        } else {
            let t = Double(p - 0.5) * 2.0
            let logF = logMin + (logMax - logMin) * t
            return "\(Int(pow(10.0, logF)))"
        }
    }
}