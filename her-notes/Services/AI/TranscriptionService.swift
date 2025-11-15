//
//  TranscriptionService.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

// MARK: - Transcription Service
@MainActor
final class TranscriptionService {
    static let shared = TranscriptionService()

    private let firebaseService = FirebaseService.shared

    private init() {}

    // MARK: - Public Methods

    /// Transcribe an audio file to text
    func transcribe(audioURL: URL, language: String? = nil) async throws -> Transcript {
        // Call Firebase Cloud Function for transcription
        let text = try await firebaseService.transcribe(audioURL: audioURL)

        print("🟡 Received transcription text: \(text.count) characters")

        // Create a simple transcript entry from the text
        let entries = parseTranscript(text)
        print("🟡 Created \(entries.count) transcript entries")

        // Estimate total duration (can be improved later)
        let estimatedDuration = TimeInterval(entries.count * 10)

        let speaker = Speaker(
            id: 1,
            name: "Speaker 1",
            color: "#007AFF",
            totalDuration: estimatedDuration,
            segmentCount: entries.count
        )

        let transcript = Transcript(
            speakers: [speaker],
            entries: entries,
            language: language ?? "en",
            confidence: 1.0
        )

        print("🟡 Created transcript with \(entries.count) entries")

        return transcript
    }

    /// Transcribe with progress updates
    func transcribeWithProgress(
        audioURL: URL,
        language: String? = nil,
        progressHandler: @escaping (Double) -> Void
    ) async throws -> Transcript {
        // Simulate progress (since we don't have real progress from the API)
        progressHandler(0.2)

        let transcript = try await transcribe(audioURL: audioURL, language: language)

        progressHandler(1.0)

        return transcript
    }

    // MARK: - Helper Methods

    /// Parse transcript text into structured entries
    /// This is a simple implementation - can be enhanced with actual timestamps
    private func parseTranscript(_ text: String) -> [TranscriptEntry] {
        // For now, split by paragraphs and create entries
        let paragraphs = text.components(separatedBy: "\n\n").filter { !$0.isEmpty }

        return paragraphs.enumerated().map { index, paragraph in
            let speakerId = (index % 2) + 1
            return TranscriptEntry(
                id: UUID().uuidString,
                speakerId: speakerId,
                speakerName: "Speaker \(speakerId)",
                timestamp: TimeInterval(index * 10), // Fake timestamps for now
                timestampDisplay: formatTimestamp(TimeInterval(index * 10)),
                text: paragraph.trimmingCharacters(in: .whitespacesAndNewlines),
                startTime: TimeInterval(index * 10),
                endTime: TimeInterval((index + 1) * 10),
                confidence: 1.0
            )
        }
    }

    private func formatTimestamp(_ seconds: TimeInterval) -> String {
        let minutes = Int(seconds) / 60
        let secs = Int(seconds) % 60
        return String(format: "%02d:%02d", minutes, secs)
    }
}

// MARK: - Advanced Transcription (Future Enhancement)
extension TranscriptionService {
    /// Get detailed transcription with timestamps and speaker diarization
    /// This would require using Whisper's verbose_json format or a different API
    func transcribeDetailed(audioURL: URL) async throws -> Transcript {
        // TODO: Implement when needed
        // This would call Whisper with response_format=verbose_json
        // and parse the detailed response with timestamps
        return try await transcribe(audioURL: audioURL)
    }
}
