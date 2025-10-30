//
//  ContentView.swift
//  djapp
//
//  Created by Anantika Mannby on 10/26/25.
//

import SwiftUI

struct ContentView: View {
    @StateObject private var dualDeck = DualDeckManager()
    @State private var selectedTrackA = "lowlife"
    @State private var selectedTrackB = "superhero"
    
    let availableTracks = ["lowlife", "superhero"]
    
    var body: some View {
        ZStack {
            // Dark gray background
            Color(red: 0.1, green: 0.1, blue: 0.1)
                .ignoresSafeArea()
            
            VStack(spacing: 8) {
                // Top Section - Dual Decks
                HStack(spacing: 8) {
                    // Left Side - Deck A
                    DeckView(
                        deck: dualDeck.deckA,
                        selectedTrack: $selectedTrackA,
                        availableTracks: availableTracks,
                        deckColor: Color(red: 0.0, green: 0.5, blue: 1.0),
                        deckName: "DECK A",
                        alignment: .leading
                    )
                    .frame(maxWidth: .infinity)

                    // Center Section - Volume Controls
                    VStack(spacing: 8) {
                        // Volume Sliders
                        HStack(spacing: 20) {
                            // Deck A Volume
                            VStack(spacing: 4) {
                                Text("A")
                                    .font(.caption)
                                    .foregroundColor(Color(red: 0.0, green: 0.5, blue: 1.0))
                                    .fontWeight(.bold)
                                
                                VSlider(
                                    value: Binding(
                                        get: { dualDeck.deckA.volume },
                                        set: { dualDeck.deckA.setVolume($0) }
                                    ),
                                    range: 0...1,
                                    accentColor: Color(red: 0.0, green: 0.5, blue: 1.0)
                                )
                                .frame(width: 40, height: 120)
                            }
                            
                            // Deck B Volume
                            VStack(spacing: 4) {
                                Text("B")
                                    .font(.caption)
                                    .foregroundColor(Color(red: 1.0, green: 0.19, blue: 0.19))
                                    .fontWeight(.bold)
                                
                                VSlider(
                                    value: Binding(
                                        get: { dualDeck.deckB.volume },
                                        set: { dualDeck.deckB.setVolume($0) }
                                    ),
                                    range: 0...1,
                                    accentColor: Color(red: 1.0, green: 0.19, blue: 0.19)
                                )
                                .frame(width: 40, height: 120)
                            }
                        }
                        
                        // Crossfader
                        VStack(spacing: 4) {
                            Text("CROSSFADER")
                                .font(.caption)
                                .foregroundColor(.white)
                                .fontWeight(.bold)
                            
                            HStack(spacing: 15) {
                                Text("A")
                                    .font(.caption)
                                    .foregroundColor(Color(red: 0.0, green: 0.5, blue: 1.0))
                                    .fontWeight(.bold)
                                
                                Slider(value: $dualDeck.crossfaderPosition, in: 0...1)
                                    .accentColor(.white)
                                    .frame(maxWidth: 200)
                                
                                Text("B")
                                    .font(.caption)
                                    .foregroundColor(Color(red: 1.0, green: 0.19, blue: 0.19))
                                    .fontWeight(.bold)
                            }
                        }
                    }
                    .padding(.horizontal, 10)

                    // Right Side - Deck B
                    DeckView(
                        deck: dualDeck.deckB,
                        selectedTrack: $selectedTrackB,
                        availableTracks: availableTracks,
                        deckColor: Color(red: 1.0, green: 0.19, blue: 0.19),
                        deckName: "DECK B",
                        alignment: .trailing
                    )
                    .frame(maxWidth: .infinity)
                }
                .padding(.horizontal, 8)
                .padding(.top, 8)
            }
        }
        .onAppear {
            dualDeck.deckA.loadAudioFile(named: selectedTrackA)
            dualDeck.deckB.loadAudioFile(named: selectedTrackB)
        }
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
            .previewInterfaceOrientation(.landscapeLeft)
    }
}
