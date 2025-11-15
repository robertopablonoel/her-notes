//
//  FirebaseService.swift
//  her-notes
//
//  Created by Claude on 11/15/25.
//

import Foundation
import FirebaseFunctions
import FirebaseStorage

// MARK: - Response Models
struct TranscribeResponse: Codable {
    let success: Bool
    let text: String
}

struct SummarizeResponse: Codable {
    let success: Bool
    let notes: String
}

struct ChatResponse: Codable {
    let success: Bool
    let answer: String
}

// MARK: - Chat Message Model
struct FirebaseChatMessage: Codable {
    let type: String
    let content: String
}

// MARK: - Firebase Service
@MainActor
final class FirebaseService {
    static let shared = FirebaseService()

    private let functions = Functions.functions()
    private let storage = Storage.storage()

    private init() {}

    // MARK: - Transcription

    /// Upload audio file to Firebase Storage and transcribe it using Cloud Function
    func transcribe(audioURL: URL) async throws -> String {
        // 1. Upload audio file to Firebase Storage
        let storageRef = storage.reference()
        let fileName = "audio/\(UUID().uuidString).m4a"
        let audioRef = storageRef.child(fileName)

        print("🟡 Uploading audio file to Firebase Storage...")
        let audioData = try Data(contentsOf: audioURL)
        _ = try await audioRef.putDataAsync(audioData)

        // 2. Call transcribe Cloud Function with the storage path
        print("🟡 Calling transcribe Cloud Function...")
        let callable = functions.httpsCallable("transcribe")
        let result = try await callable.call(["audioUrl": fileName])

        // 3. Parse response
        guard let data = result.data as? [String: Any],
              let jsonData = try? JSONSerialization.data(withJSONObject: data),
              let response = try? JSONDecoder().decode(TranscribeResponse.self, from: jsonData) else {
            throw APIError.invalidResponse
        }

        guard response.success else {
            throw APIError.invalidResponse
        }

        print("🟢 Transcription complete")
        return response.text
    }

    // MARK: - Summarization

    /// Generate meeting notes from transcript using Cloud Function
    func summarize(transcript: String) async throws -> String {
        print("🟡 Calling summarize Cloud Function...")
        let callable = functions.httpsCallable("summarize")
        let result = try await callable.call(["transcript": transcript])

        // Parse response
        guard let data = result.data as? [String: Any],
              let jsonData = try? JSONSerialization.data(withJSONObject: data),
              let response = try? JSONDecoder().decode(SummarizeResponse.self, from: jsonData) else {
            throw APIError.invalidResponse
        }

        guard response.success else {
            throw APIError.invalidResponse
        }

        print("🟢 Summarization complete")
        return response.notes
    }

    // MARK: - Chat

    /// Chat with AI about meeting notes using Cloud Function
    func chat(
        transcript: String?,
        notes: String?,
        messages: [[String: String]],
        question: String
    ) async throws -> String {
        print("🟡 Calling chat Cloud Function...")

        var data: [String: Any] = [
            "question": question,
            "messages": messages
        ]

        if let transcript = transcript {
            data["transcript"] = transcript
        }

        if let notes = notes {
            data["notes"] = notes
        }

        let callable = functions.httpsCallable("chat")
        let result = try await callable.call(data)

        // Parse response
        guard let responseData = result.data as? [String: Any],
              let jsonData = try? JSONSerialization.data(withJSONObject: responseData),
              let response = try? JSONDecoder().decode(ChatResponse.self, from: jsonData) else {
            throw APIError.invalidResponse
        }

        guard response.success else {
            throw APIError.invalidResponse
        }

        print("🟢 Chat response received")
        return response.answer
    }
}
