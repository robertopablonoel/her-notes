//
//  DetailViewModel.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class DetailViewModel {
    // MARK: - Published State
    var minute: Minute
    var selectedTab: DetailTab = .minutes
    var isPlaying: Bool = false
    var currentTime: TimeInterval = 0
    var playbackRate: Double = 1.0
    var showShareSheet: Bool = false
    var errorMessage: String?

    // MARK: - Enums
    enum DetailTab: String, CaseIterable {
        case minutes = "Minutes"
        case transcript = "Transcript"
        case chat = "Chat"
    }

    // MARK: - Services
    private let storageService: StorageService
    private let audioPlayer: AudioPlayerService

    // MARK: - Initialization
    init(minute: Minute, storageService: StorageService = .shared) {
        self.minute = minute
        self.storageService = storageService
        self.audioPlayer = AudioPlayerService()

        // Load audio if available
        if let audioURL = minute.audioUrl {
            Task { @MainActor in
                try? await self.audioPlayer.loadAudio(from: audioURL)
            }
        }
    }

    // MARK: - Audio Playback
    func togglePlayback() {
        audioPlayer.togglePlayback()
        isPlaying = audioPlayer.isPlaying
    }

    func seek(to time: TimeInterval) {
        audioPlayer.seek(to: time)
        currentTime = time
    }

    func changePlaybackRate(to rate: Double) {
        audioPlayer.setPlaybackRate(rate)
        playbackRate = rate
    }

    func seekToTranscriptEntry(_ entry: TranscriptEntry) {
        seek(to: entry.timestamp)
        if !isPlaying {
            audioPlayer.play()
            isPlaying = true
        }
    }

    func seekForward() {
        audioPlayer.seekForward()
    }

    func seekBackward() {
        audioPlayer.seekBackward()
    }

    func updatePlaybackState() {
        isPlaying = audioPlayer.isPlaying
        currentTime = audioPlayer.currentTime
    }

    // MARK: - Sharing
    func share() {
        showShareSheet = true
    }

    func dismissShareSheet() {
        showShareSheet = false
    }

    func exportAsMarkdown() -> String {
        guard let notes = minute.notes else {
            return "# \(minute.title)\n\nNo notes available."
        }
        return notes.markdown
    }

    func exportAsText() -> String {
        guard let transcript = minute.transcript else {
            return "No transcript available."
        }

        var text = "# \(minute.title)\n\n"
        text += "Duration: \(formatDuration(minute.duration))\n"
        text += "Date: \(formatDate(minute.createdAt))\n\n"
        text += "## Transcript\n\n"

        for entry in transcript.entries {
            text += "[\(entry.timestampDisplay)] \(entry.speakerName): \(entry.text)\n\n"
        }

        return text
    }

    // MARK: - Tab Management
    func selectTab(_ tab: DetailTab) {
        selectedTab = tab
    }

    // MARK: - Helper Methods
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }

    private func formatDate(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
