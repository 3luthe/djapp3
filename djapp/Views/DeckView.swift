//
//  DeckView.swift
//  djapp
//
//  Created by Anantika Mannby on 10/26/25.
//

import SwiftUI

// Reusable Deck View Component
struct DeckView: View {
    @ObservedObject var deck: AudioPlayer
    @Binding var selectedTrack: String
    let availableTracks: [String]
    let deckColor: Color
    let deckName: String
    let alignment: HorizontalAlignment
    
    var body: some View { 
        VStack(spacing: 12) {
            
            // Waveform
            WaveformView(
                waveformData: deck.waveformData,
                deckColor: deckColor,
                isPlaying: deck.isPlaying,
                currentTime: deck.currentTime,
                duration: deck.duration,
                onSeek: { time in
                    deck.seek(to: time)
                }
            )
            .padding(.horizontal, 8)
            
            // Record
            SpinningRecordView(
                isPlaying: deck.isPlaying,
                deckColor: deckColor
            ) {
                if deck.isPlaying {
                    deck.pause()
                } else {
                    deck.play()
                }
            }
            
            // Controls
            VStack(spacing: 10) {
                
                // Track Selection
                Picker("Track", selection: $selectedTrack) {
                    ForEach(availableTracks, id: \.self) { track in
                        Text(track).tag(track)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .onChange(of: selectedTrack) { _, newTrack in
                    deck.loadAudioFile(named: newTrack)
                }
                
                // Filter Slider
                FilterSlider(
                    filterPosition: Binding(
                        get: { deck.filterPosition },
                        set: { deck.setFilterPosition($0) }
                    ),
                    filterResonance: Binding(
                        get: { deck.filterResonance },
                        set: { deck.setFilterResonance($0) }
                    ),
                    deckColor: deckColor
                )
            }
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

#Preview {
    HStack(spacing: 20) {
        DeckView(
            deck: AudioPlayer(),
            selectedTrack: .constant("lowlife"),
            availableTracks: ["lowlife", "superhero"],
            deckColor: .blue,
            deckName: "DECK A",
            alignment: .leading
        )
        
        DeckView(
            deck: AudioPlayer(),
            selectedTrack: .constant("superhero"),
            availableTracks: ["lowlife", "superhero"],
            deckColor: .red,
            deckName: "DECK B",
            alignment: .trailing
        )
    }
    .padding()
    .background(Color.black)
}
