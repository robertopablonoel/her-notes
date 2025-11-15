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
        // Call OpenAI Whisper API with verbose format for better reliability
        let whisperResponse = try await openAIService.transcribeVerbose(audioURL: audioURL, language: language)

        let segments = whisperResponse.segments ?? []
        print("🟡 Received \(segments.count) segments from Whisper")

        // Merge consecutive segments into larger blocks for better readability
        let mergedEntries = mergeConsecutiveSegments(segments)
        print("🟡 Merged into \(mergedEntries.count) transcript entries")

        // Calculate total duration for speaker
        let totalDuration = whisperResponse.duration

        let speaker = Speaker(
            id: 1,
            name: "Speaker 1",
            color: "#007AFF",
            totalDuration: totalDuration,
            segmentCount: mergedEntries.count
        )

        let transcript = Transcript(
            speakers: [speaker],
            entries: mergedEntries,
            language: whisperResponse.language,
            confidence: 1.0
        )

        print("🟡 Created transcript with \(mergedEntries.count) entries")

        return transcript
    }

    /// Merge consecutive Whisper segments into larger blocks
    /// Segments are merged if they're within 2 seconds of each other
    private func mergeConsecutiveSegments(_ segments: [WhisperVerboseResponse.WhisperSegment]) -> [TranscriptEntry] {
        guard !segments.isEmpty else {
            return []
        }

        var mergedEntries: [TranscriptEntry] = []
        var currentText = ""
        var currentStartTime = segments[0].start
        var currentEndTime = segments[0].end
        var currentConfidenceSum = 0.0
        var segmentCount = 0

        let maxGapSeconds: TimeInterval = 2.0 // Merge if gap is less than 2 seconds

        for (index, segment) in segments.enumerated() {
            let gap = segment.start - currentEndTime

            // If this is the first segment or gap is small, merge it
            if index == 0 || gap <= maxGapSeconds {
                currentText += (currentText.isEmpty ? "" : " ") + segment.text.trimmingCharacters(in: .whitespacesAndNewlines)
                currentEndTime = segment.end
                currentConfidenceSum += 1.0 - (segment.noSpeechProb ?? 0.0)
                segmentCount += 1
            } else {
                // Gap is too large, create an entry and start a new one
                let avgConfidence = segmentCount > 0 ? currentConfidenceSum / Double(segmentCount) : 1.0
                let entry = TranscriptEntry(
                    id: UUID().uuidString,
                    speakerId: 1,
                    speakerName: "Speaker 1",
                    timestamp: currentStartTime,
                    timestampDisplay: formatTimestamp(currentStartTime),
                    text: currentText,
                    startTime: currentStartTime,
                    endTime: currentEndTime,
                    confidence: avgConfidence
                )
                mergedEntries.append(entry)

                // Start new segment
                currentText = segment.text.trimmingCharacters(in: .whitespacesAndNewlines)
                currentStartTime = segment.start
                currentEndTime = segment.end
                currentConfidenceSum = 1.0 - (segment.noSpeechProb ?? 0.0)
                segmentCount = 1
            }
        }

        // Add the last entry
        if !currentText.isEmpty {
            let avgConfidence = segmentCount > 0 ? currentConfidenceSum / Double(segmentCount) : 1.0
            let entry = TranscriptEntry(
                id: UUID().uuidString,
                speakerId: 1,
                speakerName: "Speaker 1",
                timestamp: currentStartTime,
                timestampDisplay: formatTimestamp(currentStartTime),
                text: currentText,
                startTime: currentStartTime,
                endTime: currentEndTime,
                confidence: avgConfidence
            )
            mergedEntries.append(entry)
        }

        return mergedEntries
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
