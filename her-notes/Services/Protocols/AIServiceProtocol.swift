//
//  AIServiceProtocol.swift
//  her-notes
//
//  Protocol-based service layer for AI operations
//  This allows easy swapping of implementations (Firebase, direct API, mock, etc.)
//

import Foundation

/// Protocol for AI transcription services
protocol TranscriptionServiceProtocol {
    func transcribe(audioURL: URL, language: String?) async throws -> Transcript
}

/// Protocol for AI summarization services
protocol SummarizationServiceProtocol {
    func summarize(transcript: Transcript) async throws -> Notes
    func customSummarize(transcript: Transcript, instructions: String) async throws -> String
}

/// Protocol for AI chat services
protocol ChatServiceProtocol {
    func chat(
        transcript: String?,
        notes: String?,
        messages: [[String: String]],
        question: String
    ) async throws -> String
}

/// Combined AI service protocol
protocol AIServiceProtocol: TranscriptionServiceProtocol, SummarizationServiceProtocol, ChatServiceProtocol {
    // Combines all AI capabilities
}

// MARK: - Error Types

enum AIServiceError: LocalizedError {
    case transcriptionFailed(reason: String)
    case summarizationFailed(reason: String)
    case chatFailed(reason: String)
    case invalidInput(field: String)
    case networkError(underlying: Error)
    case rateLimitExceeded
    case authenticationFailed

    var errorDescription: String? {
        switch self {
        case .transcriptionFailed(let reason):
            return "Transcription failed: \(reason)"
        case .summarizationFailed(let reason):
            return "Summarization failed: \(reason)"
        case .chatFailed(let reason):
            return "Chat failed: \(reason)"
        case .invalidInput(let field):
            return "Invalid input for \(field)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .rateLimitExceeded:
            return "Rate limit exceeded. Please try again later."
        case .authenticationFailed:
            return "Authentication failed. Please check your configuration."
        }
    }
}
