//
//  OpenAIService.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

// MARK: - Whisper Response Models
struct WhisperResponse: Codable {
    let text: String
}

struct WhisperVerboseResponse: Codable {
    let task: String?
    let language: String
    let duration: Double
    let text: String
    let segments: [WhisperSegment]?

    struct WhisperSegment: Codable {
        let id: Int
        let seek: Int?
        let start: Double
        let end: Double
        let text: String
        let tokens: [Int]?
        let temperature: Double?
        let avgLogprob: Double?
        let compressionRatio: Double?
        let noSpeechProb: Double?

        enum CodingKeys: String, CodingKey {
            case id, seek, start, end, text, tokens, temperature
            case avgLogprob = "avg_logprob"
            case compressionRatio = "compression_ratio"
            case noSpeechProb = "no_speech_prob"
        }
    }
}

// MARK: - GPT Response Models
struct ChatCompletionResponse: Codable {
    let id: String
    let object: String
    let created: Int
    let model: String
    let choices: [ChatChoice]
    let usage: Usage?

    struct ChatChoice: Codable {
        let index: Int
        let message: ChatMessage
        let finishReason: String?

        enum CodingKeys: String, CodingKey {
            case index
            case message
            case finishReason = "finish_reason"
        }
    }

    struct ChatMessage: Codable {
        let role: String
        let content: String
    }

    struct Usage: Codable {
        let promptTokens: Int?
        let completionTokens: Int?
        let totalTokens: Int?

        enum CodingKeys: String, CodingKey {
            case promptTokens = "prompt_tokens"
            case completionTokens = "completion_tokens"
            case totalTokens = "total_tokens"
        }
    }
}

// MARK: - Request Models
struct ChatCompletionRequest: Codable {
    let model: String
    let messages: [Message]
    let temperature: Double?
    let maxTokens: Int?

    struct Message: Codable {
        let role: String
        let content: String
    }

    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case temperature
        case maxTokens = "max_tokens"
    }
}

// MARK: - OpenAI Service
@MainActor
final class OpenAIService {
    static let shared = OpenAIService()

    private let apiClient = APIClient.shared
    private let baseURL = "https://api.openai.com/v1"

    private var apiKey: String? {
        let key = Config.AI.openAIKey
        return key.isEmpty ? nil : key
    }

    private init() {}

    // MARK: - Whisper Transcription

    func transcribe(audioURL: URL, language: String? = nil) async throws -> String {
        let verboseResponse = try await transcribeVerbose(audioURL: audioURL, language: language)
        return verboseResponse.text
    }

    func transcribeVerbose(audioURL: URL, language: String? = nil) async throws -> WhisperVerboseResponse {
        guard let apiKey = apiKey, !apiKey.isEmpty else {
            throw APIError.missingAPIKey
        }

        guard let url = URL(string: "\(baseURL)/audio/transcriptions") else {
            throw APIError.invalidURL
        }

        // Read audio file
        let audioData = try Data(contentsOf: audioURL)
        print("🟡 Audio file size: \(audioData.count / 1024) KB")

        // Prepare additional fields - using verbose_json for more reliable responses
        var fields: [String: String] = [
            "model": "whisper-1",
            "response_format": "verbose_json"
        ]

        if let language = language {
            fields["language"] = language
        }

        let headers = [
            "Authorization": "Bearer \(apiKey)"
        ]

        print("🟡 Starting Whisper transcription with verbose_json format...")
        let response: WhisperVerboseResponse = try await apiClient.uploadMultipartFormData(
            url: url,
            method: .post,
            headers: headers,
            fileData: audioData,
            fileName: audioURL.lastPathComponent,
            fileFieldName: "file",
            mimeType: "audio/m4a",
            additionalFields: fields
        )

        print("🟡 Whisper response received:")
        print("🟡 - Language: \(response.language)")
        print("🟡 - Duration: \(response.duration)s")
        print("🟡 - Segments: \(response.segments?.count ?? 0)")
        print("🟡 - Total text length: \(response.text.count) characters")

        return response
    }

    // MARK: - GPT Chat Completion

    func chatCompletion(
        messages: [ChatCompletionRequest.Message],
        model: String = "gpt-4o-mini",
        temperature: Double = 0.7,
        maxTokens: Int? = nil
    ) async throws -> String {
        guard let apiKey = apiKey, !apiKey.isEmpty else {
            throw APIError.missingAPIKey
        }

        guard let url = URL(string: "\(baseURL)/chat/completions") else {
            throw APIError.invalidURL
        }

        let headers = [
            "Authorization": "Bearer \(apiKey)",
            "Content-Type": "application/json"
        ]

        let request = ChatCompletionRequest(
            model: model,
            messages: messages,
            temperature: temperature,
            maxTokens: maxTokens
        )

        let response: ChatCompletionResponse = try await apiClient.requestWithEncodableBody(
            url: url,
            method: .post,
            headers: headers,
            body: request
        )

        guard let firstChoice = response.choices.first else {
            throw APIError.invalidResponse
        }

        return firstChoice.message.content
    }

    // MARK: - Convenience Methods

    func generateMinutes(from transcript: String) async throws -> String {
        let systemPrompt = """
        You are an expert at analyzing meeting transcripts and creating structured, actionable meeting minutes.

        Your task is to:
        1. Identify and summarize key discussion points
        2. Extract action items with clear owners (if mentioned)
        3. Highlight important decisions made
        4. Note any questions or issues that remain unresolved
        5. Capture important deadlines or timelines mentioned

        Format the output as markdown with clear sections:
        - **Summary**: Brief overview of the meeting
        - **Key Points**: Main topics discussed
        - **Decisions**: Important decisions made
        - **Action Items**: Tasks to be completed (with owners if mentioned)
        - **Open Questions**: Unresolved issues or questions
        """

        let userPrompt = """
        Please analyze this transcript and create structured meeting minutes:

        \(transcript)
        """

        let messages = [
            ChatCompletionRequest.Message(role: "system", content: systemPrompt),
            ChatCompletionRequest.Message(role: "user", content: userPrompt)
        ]

        return try await chatCompletion(
            messages: messages,
            model: "gpt-4o-mini",
            temperature: 0.5,
            maxTokens: 2000
        )
    }

    func answerQuestion(about transcript: String, question: String, conversationHistory: [ChatCompletionRequest.Message] = []) async throws -> String {
        let systemPrompt = """
        You are a helpful assistant that answers questions about meeting transcripts.
        Provide accurate, concise answers based only on the information in the transcript.
        If the answer is not in the transcript, say so clearly.
        """

        var messages = [
            ChatCompletionRequest.Message(role: "system", content: systemPrompt),
            ChatCompletionRequest.Message(role: "system", content: "Transcript:\n\(transcript)")
        ]

        // Add conversation history
        messages.append(contentsOf: conversationHistory)

        // Add current question
        messages.append(ChatCompletionRequest.Message(role: "user", content: question))

        return try await chatCompletion(
            messages: messages,
            model: "gpt-4o-mini",
            temperature: 0.7,
            maxTokens: 500
        )
    }
}
