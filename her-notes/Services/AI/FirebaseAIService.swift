//
//  FirebaseAIService.swift
//  her-notes
//
//  Firebase implementation of AIServiceProtocol
//  This adapter pattern allows swapping Firebase for another provider
//

import Foundation

@MainActor
final class FirebaseAIService: AIServiceProtocol {
    private let firebaseService = FirebaseService.shared
    private let transcriptionService = TranscriptionService.shared
    private let summarizationService = SummarizationService.shared
    private let logger = AppLogger.shared

    init() {}

    // MARK: - TranscriptionServiceProtocol

    func transcribe(audioURL: URL, language: String?) async throws -> Transcript {
        logger.info("Starting transcription via Firebase")
        do {
            return try await transcriptionService.transcribe(audioURL: audioURL, language: language)
        } catch {
            logger.error("Transcription failed: \(error.localizedDescription)")
            throw AIServiceError.transcriptionFailed(reason: error.localizedDescription)
        }
    }

    // MARK: - SummarizationServiceProtocol

    func summarize(transcript: Transcript) async throws -> Notes {
        logger.info("Starting summarization via Firebase")
        do {
            return try await summarizationService.summarize(transcript: transcript)
        } catch {
            logger.error("Summarization failed: \(error.localizedDescription)")
            throw AIServiceError.summarizationFailed(reason: error.localizedDescription)
        }
    }

    func customSummarize(transcript: Transcript, instructions: String) async throws -> String {
        logger.info("Starting custom summarization via Firebase")
        do {
            return try await summarizationService.customSummarize(
                transcript: transcript,
                instructions: instructions
            )
        } catch {
            logger.error("Custom summarization failed: \(error.localizedDescription)")
            throw AIServiceError.summarizationFailed(reason: error.localizedDescription)
        }
    }

    // MARK: - ChatServiceProtocol

    func chat(
        transcript: String?,
        notes: String?,
        messages: [[String: String]],
        question: String
    ) async throws -> String {
        logger.info("Starting chat via Firebase")
        do {
            return try await firebaseService.chat(
                transcript: transcript,
                notes: notes,
                messages: messages,
                question: question
            )
        } catch {
            logger.error("Chat failed: \(error.localizedDescription)")
            throw AIServiceError.chatFailed(reason: error.localizedDescription)
        }
    }
}
