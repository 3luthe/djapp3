//
//  SpinningRecordView.swift
//  djapp
//
//  Created by Anantika Mannby on 10/26/25.
//

import SwiftUI

// Spinning Record View
struct SpinningRecordView: View {
    let isPlaying: Bool
    let deckColor: Color
    let onTap: () -> Void
    
    @State private var rotationAngle: Double = 0
    
    var body: some View {
        Button(action: onTap) {
            ZStack {
                // Record image
                Group {
                    if let uiImage = UIImage(named: "record") {
                        Image(uiImage: uiImage)
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                            .frame(width: 150, height: 150)
                            .colorMultiply(deckColor.opacity(0.8))
                    } else {
                        // Fallback: Draw circles if image not found
                        Circle()
                            .stroke(deckColor, lineWidth: 6)
                            .frame(width: 150, height: 150)
                        
                        ForEach(0..<4) { index in
                            Circle()
                                .stroke(Color.white.opacity(0.3), lineWidth: 1)
                                .frame(width: CGFloat(135 - index * 15), height: CGFloat(135 - index * 15))
                        }
                    }
                }
                .rotationEffect(.degrees(rotationAngle))
                
                // Center label area (doesn't rotate)
                Circle()
                    .fill(Color.black)
                    .frame(width: 45, height: 45)
                    .overlay(
                        Circle()
                            .stroke(Color.white, lineWidth: 2)
                    )
                
                // Play/Pause icon (doesn't rotate)
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3)
                    .foregroundColor(deckColor)
            }
        }
        .onChange(of: isPlaying) { _, playing in
            if playing {
                withAnimation(.linear(duration: 2).repeatForever(autoreverses: false)) {
                    rotationAngle = 360
                }
            } else {
                withAnimation(.easeOut(duration: 0.5)) {
                    rotationAngle = rotationAngle.truncatingRemainder(dividingBy: 360)
                }
            }
        }
    }
}

#Preview {
    HStack(spacing: 40) {
        SpinningRecordView(
            isPlaying: true,
            deckColor: .blue
        ) {
            print("Deck A tapped")
        }
        
        SpinningRecordView(
            isPlaying: false,
            deckColor: .red
        ) {
            print("Deck B tapped")
        }
    }
    .padding()
    .background(Color.black)
}
