//
//  SoundtrackPlayer.swift
//  CyberFlex
//

import AVFoundation
import Foundation

@Observable
final class SoundtrackPlayer {
    private var player: AVAudioPlayer?
    private let muteKey = "cyberflex.soundtrack.muted"

    var isMuted: Bool {
        didSet {
            UserDefaults.standard.set(isMuted, forKey: muteKey)
            applyMuteState()
        }
    }

    /// Quiet by default — ambient bed, not foreground music.
    var volume: Float = 0.18 {
        didSet { player?.volume = isMuted ? 0 : volume }
    }

    init() {
        isMuted = UserDefaults.standard.bool(forKey: muteKey)
        configureSession()
        loadPlayer()
    }

    func startIfNeeded() {
        guard let player else { return }
        if !player.isPlaying {
            player.play()
        }
    }

    func toggleMute() {
        isMuted.toggle()
    }

    private func configureSession() {
        let session = AVAudioSession.sharedInstance()
        do {
            try session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try session.setActive(true)
        } catch {
            // Non-fatal — app works without audio
        }
    }

    private func loadPlayer() {
        guard let url = Bundle.main.url(forResource: "ambient_soundtrack", withExtension: "m4a") else {
            return
        }
        do {
            let audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer.numberOfLoops = -1
            audioPlayer.volume = isMuted ? 0 : volume
            audioPlayer.prepareToPlay()
            player = audioPlayer
        } catch {
            player = nil
        }
    }

    private func applyMuteState() {
        player?.volume = isMuted ? 0 : volume
    }
}
