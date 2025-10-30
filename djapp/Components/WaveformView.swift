//
//  WaveformView.swift
//  djapp
//
//  Created by Anantika Mannby on 10/26/25.
//

import SwiftUI

// Waveform View Component
struct WaveformView: View {
    let waveformData: [Float]
    let deckColor: Color
    let isPlaying: Bool
    let currentTime: TimeInterval
    let duration: TimeInterval
    let onSeek: (TimeInterval) -> Void
    
    @State private var isDragging = false
    @State private var dragProgress: Double = 0
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            ZStack {
                // Background
                RoundedRectangle(cornerRadius: 8)
                    .fill(Color.black.opacity(0.3))
                    .stroke(deckColor.opacity(0.5), lineWidth: 1)
                
                if !waveformData.isEmpty {
                    // Waveform visualization
                    Path { path in
                        let pointWidth = width / CGFloat(waveformData.count)
                        let centerY = height / 2
                        
                        for (index, amplitude) in waveformData.enumerated() {
                            let x = CGFloat(index) * pointWidth
                            let barHeight = CGFloat(amplitude) * height * 0.8
                            let y = centerY - barHeight / 2
                            
                            path.addRect(CGRect(x: x, y: y, width: max(1, pointWidth), height: barHeight))
                        }
                    }
                    .fill(deckColor.opacity(0.7))
                    
                    // Progress indicator
                    if duration > 0 {
                        let progress = isDragging ? dragProgress : (currentTime / duration)
                        let progressX = width * progress
                        
                        Path { path in
                            path.move(to: CGPoint(x: progressX, y: 0))
                            path.addLine(to: CGPoint(x: progressX, y: height))
                        }
                        .stroke(Color.white, lineWidth: 2)
                        .opacity(isPlaying ? 1.0 : 0.5)
                        
                        // Progress handle (draggable circle)
                        Circle()
                            .fill(Color.white)
                            .frame(width: 12, height: 12)
                            .position(x: progressX, y: height / 2)
                            .opacity(isDragging ? 1.0 : 0.8)
                    }
                } else {
                    // Placeholder when no waveform data
                    Text("No waveform data")
                        .font(.caption)
                        .foregroundColor(deckColor.opacity(0.5))
                }
            }
            .contentShape(Rectangle()) // Make entire area tappable
            .onTapGesture { location in
                if duration > 0 {
                    let progress = location.x / width
                    let seekTime = TimeInterval(progress) * duration
                    onSeek(seekTime)
                }
            }
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { value in
                        if duration > 0 {
                            isDragging = true
                            let progress = max(0, min(1, value.location.x / width))
                            dragProgress = progress
                        }
                    }
                    .onEnded { value in
                        if duration > 0 {
                            let progress = max(0, min(1, value.location.x / width))
                            let seekTime = TimeInterval(progress) * duration
                            onSeek(seekTime)
                            isDragging = false
                        }
                    }
            )
        }
        .frame(height: 60)
    }
}

#Preview {
    VStack(spacing: 20) {
        WaveformView(
            waveformData: (0..<100).map { _ in Float.random(in: 0...1) },
            deckColor: .blue,
            isPlaying: true,
            currentTime: 30,
            duration: 120,
            onSeek: { time in
                print("Seek to: \(time)")
            }
        )
        .frame(height: 60)
        
        WaveformView(
            waveformData: [],
            deckColor: .red,
            isPlaying: false,
            currentTime: 0,
            duration: 0,
            onSeek: { time in
                print("Seek to: \(time)")
            }
        )
        .frame(height: 60)
    }
    .padding()
    .background(Color.black)
}
