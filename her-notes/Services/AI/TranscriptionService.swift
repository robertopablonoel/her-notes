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

    private let openAIService = OpenAIService.shared

    private init() {}

    // MARK: - Public Methods

    /// Transcribe an audio file to text
    func transcribe(audioURL: URL, language: String? = nil) async throws -> Transcript {
        // Call OpenAI Whisper API
        let transcriptText = try await openAIService.transcribe(audioURL: audioURL, language: language)

        // Create transcript object
        // Note: Whisper doesn't provide timestamps by default in the simple API
        // For now, we'll create a single entry. Later, we can use the verbose API for timestamps
        let speaker = Speaker(
            id: 1,
            name: "Speaker 1",
            color: "#007AFF",
            totalDuration: 0,
            segmentCount: 1
        )

        let entry = TranscriptEntry(
            id: UUID().uuidString,
            speakerId: 1,
            speakerName: "Speaker 1",
            timestamp: 0,
            timestampDisplay: "00:00",
            text: transcriptText,
            startTime: 0,
            endTime: 0,
            confidence: 1.0
        )

        let transcript = Transcript(
            speakers: [speaker],
            entries: [entry],
            language: language ?? "en",
            confidence: 1.0
        )

        return transcript
    }

    /// Transcribe with progress updates
    func transcribeWithProgress(
        audioURL: URL,
        language: String? = nil,
        progressHandler: @escaping (Double) -> Void
    ) async throws -> Transcript {
        // Simulate progress (since we don't have real progress from the API)
        progressHandler(0.1)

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
