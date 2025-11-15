//
//  AudioPlayerService.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import AVFoundation
import Combine

/// Service responsible for audio playback using AVFoundation
@MainActor
final class AudioPlayerService: NSObject, ObservableObject {
    // MARK: - Published Properties
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var playbackRate: Double = 1.0
    @Published var isLoading = false
    @Published var error: String?

    // MARK: - Private Properties
    private var player: AVPlayer?
    private var playerItem: AVPlayerItem?
    private var timeObserver: Any?
    private var statusObserver: NSKeyValueObservation?
    private var rateObserver: NSKeyValueObservation?

    // MARK: - Enums
    enum PlaybackError: LocalizedError {
        case invalidURL
        case loadingFailed(String)
        case playbackFailed(String)

        var errorDescription: String? {
            switch self {
            case .invalidURL:
                return "Invalid audio file URL"
            case .loadingFailed(let message):
                return "Failed to load audio: \(message)"
            case .playbackFailed(let message):
                return "Playback failed: \(message)"
            }
        }
    }

    // MARK: - Initialization
    override init() {
        super.init()
        configureAudioSession()
    }

    deinit {
        // Cleanup synchronously - don't access @Published properties
        if let timeObserver = timeObserver {
            player?.removeTimeObserver(timeObserver)
        }
        statusObserver?.invalidate()
        rateObserver?.invalidate()
        player?.pause()
        player = nil
    }

    // MARK: - Audio Session Configuration
    private func configureAudioSession() {
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .default)
            try session.setActive(true)
        } catch {
            print("Failed to configure audio session: \(error)")
        }
    }

    // MARK: - Loading Audio
    func loadAudio(from url: URL) async throws {
        isLoading = true
        error = nil

        // Cleanup previous player
        cleanup()

        // Create player item
        let asset = AVAsset(url: url)
        playerItem = AVPlayerItem(asset: asset)

        // Create player
        player = AVPlayer(playerItem: playerItem)

        // Set up observations
        setupObservations()

        // Wait for player to be ready
        do {
            let status = try await playerItem?.asset.load(.duration)
            if let duration = status {
                self.duration = CMTimeGetSeconds(duration)
            }
            isLoading = false
        } catch {
            isLoading = false
            self.error = error.localizedDescription
            throw PlaybackError.loadingFailed(error.localizedDescription)
        }
    }

    // MARK: - Playback Control
    func play() {
        guard let player = player else { return }

        player.play()
        player.rate = Float(playbackRate)
        isPlaying = true
    }

    func pause() {
        player?.pause()
        isPlaying = false
    }

    func togglePlayback() {
        if isPlaying {
            pause()
        } else {
            play()
        }
    }

    func seek(to time: TimeInterval) {
        guard let player = player else { return }

        let cmTime = CMTime(seconds: time, preferredTimescale: 600)
        player.seek(to: cmTime) { [weak self] completed in
            Task { @MainActor [weak self] in
                if completed {
                    self?.currentTime = time
                }
            }
        }
    }

    func seekForward(_ seconds: TimeInterval = 15) {
        let newTime = min(currentTime + seconds, duration)
        seek(to: newTime)
    }

    func seekBackward(_ seconds: TimeInterval = 15) {
        let newTime = max(currentTime - seconds, 0)
        seek(to: newTime)
    }

    func setPlaybackRate(_ rate: Double) {
        playbackRate = rate
        if isPlaying {
            player?.rate = Float(rate)
        }
    }

    func stop() {
        pause()
        seek(to: 0)
    }

    // MARK: - Private Methods
    private func setupObservations() {
        guard let player = player, let playerItem = playerItem else { return }

        // Time observer
        let interval = CMTime(seconds: 0.1, preferredTimescale: 600)
        timeObserver = player.addPeriodicTimeObserver(forInterval: interval, queue: .main) { [weak self] time in
            Task { @MainActor [weak self] in
                self?.currentTime = CMTimeGetSeconds(time)
            }
        }

        // Status observer
        statusObserver = playerItem.observe(\.status, options: [.new]) { [weak self] item, _ in
            Task { @MainActor [weak self] in
                switch item.status {
                case .failed:
                    self?.error = item.error?.localizedDescription
                    self?.isPlaying = false
                case .readyToPlay:
                    self?.error = nil
                case .unknown:
                    break
                @unknown default:
                    break
                }
            }
        }

        // Rate observer (to detect when playback ends)
        rateObserver = player.observe(\.rate, options: [.new]) { [weak self] player, _ in
            Task { @MainActor [weak self] in
                if player.rate == 0 && self?.isPlaying == true {
                    // Playback ended or was paused externally
                    if self?.currentTime ?? 0 >= (self?.duration ?? 0) - 0.1 {
                        // Reached end
                        self?.isPlaying = false
                        self?.seek(to: 0)
                    }
                }
            }
        }
    }

    private func cleanup() {
        // Remove observers
        if let timeObserver = timeObserver {
            player?.removeTimeObserver(timeObserver)
            self.timeObserver = nil
        }

        statusObserver?.invalidate()
        statusObserver = nil

        rateObserver?.invalidate()
        rateObserver = nil

        // Clean up player
        player?.pause()
        player = nil
        playerItem = nil

        // Reset state
        isPlaying = false
        currentTime = 0
        duration = 0
    }

    // MARK: - Utility Methods
    func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    func formattedCurrentTime() -> String {
        formatTime(currentTime)
    }

    func formattedDuration() -> String {
        formatTime(duration)
    }

    func formattedRemainingTime() -> String {
        let remaining = max(0, duration - currentTime)
        return "-" + formatTime(remaining)
    }

    var progress: Double {
        guard duration > 0 else { return 0 }
        return currentTime / duration
    }
}
