//
//  AudioPlayer.swift
//  djapp
//
//  Created by Anantika Mannby on 10/26/25.
//

import Foundation
import AVFoundation
import SwiftUI
import Combine
import Accelerate

class AudioPlayer: NSObject, ObservableObject {
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var currentTrack: String = ""
    @Published var volume: Float = 1.0
    @Published var pitch: Float = 0.0
    @Published var tempo: Float = 1.0
    @Published var waveformData: [Float] = []
    @Published var filterPosition: Float = 0.5 // 0.0 = full LPF, 0.5 = bypass, 1.0 = full HPF
    @Published var filterResonance: Float = 0.8 // Q factor for resonance
    
    private var audioPlayer: AVAudioPlayer?
    private var timer: Timer?
    private var audioFile: AVAudioFile?
    private var audioEngine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var filter: AVAudioUnitEQ?
    
    override init() {
        super.init()
        setupAudioSession()
    }
    
    private func setupAudioSession() {
        do {
            try AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
            try AVAudioSession.sharedInstance().setActive(true)
            
            // Setup audio engine with high pass filter
            setupAudioEngine()
        } catch {
            print("Failed to setup audio session: \(error)")
        }
    }
    
    private func setupAudioEngine() {
        audioEngine = AVAudioEngine()
        playerNode = AVAudioPlayerNode()
        filter = AVAudioUnitEQ(numberOfBands: 1) // Single band that we'll reconfigure
        
        guard let engine = audioEngine,
              let player = playerNode,
              let eqFilter = filter else { return }
        
        // Attach nodes to engine
        engine.attach(player)
        engine.attach(eqFilter)
        
        // Connect nodes: player -> filter -> output
        engine.connect(player, to: eqFilter, format: nil)
        engine.connect(eqFilter, to: engine.mainMixerNode, format: nil)
        
        // Configure filter with initial values
        updateFilterConfiguration()
        
        do {
            try engine.start()
            print("Audio engine started successfully")
            print("Engine is running: \(engine.isRunning)")
            print("Player node attached: \(engine.attachedNodes.contains(player))")
            print("Filter node attached: \(engine.attachedNodes.contains(eqFilter))")
        } catch {
            print("Failed to start audio engine: \(error)")
        }
    }
    
    private func updateFilterConfiguration() {
        guard let eqFilter = filter else { 
            print("Filter is nil!")
            return 
        }
        
        // Calculate frequencies based on filter position
        let (hpfFreq, lpfFreq, hpfGain, lpfGain) = calculateFilterParameters()
        
        print("Updating filter: HPF=\(hpfFreq)Hz gain=\(hpfGain)dB, LPF=\(lpfFreq)Hz gain=\(lpfGain)dB")
        
        // Configure single band based on which filter is active
        if filterPosition < 0.5 {
            // Low Pass Filter active
            eqFilter.bands[0].filterType = .lowPass
            eqFilter.bands[0].frequency = lpfFreq
            eqFilter.bands[0].gain = lpfGain
            eqFilter.bands[0].bandwidth = filterResonance
            eqFilter.bands[0].bypass = lpfGain < -90.0
            print("Configured LPF: \(lpfFreq)Hz, gain: \(lpfGain)dB, bypass: \(eqFilter.bands[0].bypass)")
        } else if filterPosition > 0.5 {
            // High Pass Filter active
            eqFilter.bands[0].filterType = .highPass
            eqFilter.bands[0].frequency = hpfFreq
            eqFilter.bands[0].gain = hpfGain
            eqFilter.bands[0].bandwidth = filterResonance
            eqFilter.bands[0].bypass = hpfGain < -90.0
            print("Configured HPF: \(hpfFreq)Hz, gain: \(hpfGain)dB, bypass: \(eqFilter.bands[0].bypass)")
        } else {
            // Bypass (center position)
            eqFilter.bands[0].bypass = true
            print("Filter bypassed")
        }
    }
    
    private func calculateFilterParameters() -> (hpfFreq: Float, lpfFreq: Float, hpfGain: Float, lpfGain: Float) {
        let position = filterPosition
        
        // Logarithmic frequency mapping for musical feel
        let logMin = log10(30.0)    // 30 Hz
        let logMax = log10(18000.0) // 18 kHz
        
        var hpfFreq: Float = 30.0
        var lpfFreq: Float = 18000.0
        var hpfGain: Float = -96.0 // Off
        var lpfGain: Float = -96.0 // Off
        
        if position < 0.5 {
            // Low Pass Filter range: 0.0 to 0.5
            let lpfPosition = position * 2.0 // Map 0.0-0.5 to 0.0-1.0
            let logFreq = logMin + (logMax - logMin) * Double(lpfPosition)
            lpfFreq = Float(pow(10.0, logFreq))
            
            // Smooth gain curve - keep LPF active even at extreme left
            if lpfPosition > 0.95 {
                lpfGain = -6.0 // Slight fade to avoid harshness
            } else {
                lpfGain = 0.0 // Full effect (including at position 0.0)
            }
            
        } else if position > 0.5 {
            // High Pass Filter range: 0.5 to 1.0
            let hpfPosition = (position - 0.5) * 2.0 // Map 0.5-1.0 to 0.0-1.0
            let logFreq = logMin + (logMax - logMin) * Double(hpfPosition)
            hpfFreq = Float(pow(10.0, logFreq))
            
            // Smooth gain curve - keep HPF active even at extreme right
            if hpfPosition > 0.95 {
                hpfGain = -6.0 // Slight fade to avoid harshness
            } else {
                hpfGain = 0.0 // Full effect (including at position 1.0)
            }
        }
        // At position 0.5, both filters are off (bypass)
        
        return (hpfFreq, lpfFreq, hpfGain, lpfGain)
    }
    
    func loadAudioFile(named fileName: String) {
        guard let url = Bundle.main.url(forResource: fileName, withExtension: "mp3") else {
            print("Could not find audio file: \(fileName).mp3")
            return
        }
        
        do {
            // Load audio file for waveform analysis and playback
            audioFile = try AVAudioFile(forReading: url)
            
            // Stop current playback if any
            playerNode?.stop()
            
            // Schedule the file for playback on the player node
            if let player = playerNode, let file = audioFile {
                player.scheduleFile(file, at: nil) { [weak self] in
                    DispatchQueue.main.async {
                        self?.isPlaying = false
                        self?.currentTime = 0
                        self?.stopTimer()
                    }
                }
                print("Audio file scheduled: \(fileName)")
            }
            
            // Get duration from audio file
            duration = Double(audioFile?.length ?? 0) / (audioFile?.fileFormat.sampleRate ?? 44100)
            currentTrack = fileName
            
            // Generate waveform data
            generateWaveformData()
            
            print("Loaded audio file: \(fileName)")
        } catch {
            print("Error loading audio file: \(error)")
        }
    }
    
    func play() {
        guard let player = playerNode else { 
            print("Player node is nil!")
            return 
        }
        
        if !player.isPlaying {
            player.play()
            isPlaying = true
            startTimer()
            print("Player started - isPlaying: \(player.isPlaying)")
        }
    }
    
    func pause() {
        playerNode?.pause()
        isPlaying = false
        stopTimer()
    }
    
    func stop() {
        playerNode?.stop()
        isPlaying = false
        currentTime = 0
        stopTimer()
    }
    
    func seek(to time: TimeInterval) {
        guard let player = playerNode, let file = audioFile else { return }
        
        let sampleRate = file.fileFormat.sampleRate
        let framePosition = AVAudioFramePosition(time * sampleRate)
        
        player.stop()
        player.scheduleFile(file, at: AVAudioTime(sampleTime: framePosition, atRate: sampleRate)) { [weak self] in
            DispatchQueue.main.async {
                self?.isPlaying = false
                self?.currentTime = 0
                self?.stopTimer()
            }
        }
        
        if isPlaying {
            player.play()
        }
        
        currentTime = time
    }
    
    func setVolume(_ newVolume: Float) {
        volume = newVolume
        playerNode?.volume = newVolume
    }
    
    func setFilterPosition(_ position: Float) {
        print("Setting filter position to: \(position)")
        filterPosition = max(0.0, min(1.0, position))
        updateFilterConfiguration()
    }
    
    func setFilterResonance(_ resonance: Float) {
        filterResonance = max(0.1, min(6.0, resonance))
        updateFilterConfiguration()
    }
    
    func setPitch(_ newPitch: Float) {
        pitch = newPitch
    }
    
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
            if let player = self.playerNode, let file = self.audioFile {
                if let lastRenderTime = player.lastRenderTime,
                   let playerTime = player.playerTime(forNodeTime: lastRenderTime) {
                    self.currentTime = Double(playerTime.sampleTime) / file.fileFormat.sampleRate
                }
            }
        }
    }
    
    private func stopTimer() {
        timer?.invalidate()
        timer = nil
    }
    
    private func generateWaveformData() {
        guard let audioFile = audioFile else { return }
        
        let frameCount = UInt32(audioFile.length)
        let bufferSize = frameCount // Read the entire file
        let buffer = AVAudioPCMBuffer(pcmFormat: audioFile.processingFormat, frameCapacity: bufferSize)
        
        do {
            // Reset file position to beginning
            audioFile.framePosition = 0
            try audioFile.read(into: buffer!)
            
            guard let channelData = buffer?.floatChannelData?[0] else { return }
            let actualFrameCount = Int(buffer!.frameLength)
            
            // Downsample for visualization (take every nth sample)
            let downsampleFactor = max(1, actualFrameCount / 300) // Target ~300 points for better detail
            var waveformPoints: [Float] = []
            
            for i in stride(from: 0, to: actualFrameCount, by: downsampleFactor) {
                let sample = abs(channelData[i])
                waveformPoints.append(sample)
            }
            
            // Normalize the waveform data
            if let maxValue = waveformPoints.max() {
                waveformData = waveformPoints.map { $0 / maxValue }
            } else {
                waveformData = waveformPoints
            }
            
            print("Generated waveform with \(waveformData.count) points from \(actualFrameCount) frames")
            
        } catch {
            print("Error generating waveform data: \(error)")
            waveformData = []
        }
    }
    
    deinit {
        stopTimer()
    }
}

class DualDeckManager: ObservableObject {
    @Published var deckA = AudioPlayer()
    @Published var deckB = AudioPlayer()
    @Published var crossfaderPosition: Float = 0.5
    
    init() {
        $crossfaderPosition
            .sink { [weak self] position in
                self?.updateCrossfader(position)
            }
            .store(in: &cancellables)
        
        deckA.$isPlaying
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
        
        deckB.$isPlaying
            .sink { [weak self] _ in
                self?.objectWillChange.send()
            }
            .store(in: &cancellables)
    }
    
    private var cancellables = Set<AnyCancellable>()
    
    private func updateCrossfader(_ position: Float) {
        let deckAVolume = position <= 0.5 ? 1.0 : 2.0 * (1.0 - position)
        let deckBVolume = position >= 0.5 ? 1.0 : 2.0 * position
        
        deckA.setVolume(deckAVolume)
        deckB.setVolume(deckBVolume)
    }
}