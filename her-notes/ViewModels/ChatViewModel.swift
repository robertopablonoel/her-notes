//
//  ChatViewModel.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import SwiftData
import Observation

@Observable
@MainActor
final class ChatViewModel {
    // MARK: - Published State
    var minute: Minute
    var messages: [ChatMessage] = []
    var inputText: String = ""
    var isLoading: Bool = false
    var isSendingMessage: Bool = false
    var suggestedActions: [SuggestedAction] = []
    var errorMessage: String?

    // MARK: - Services
    private let storageService: StorageService
    private let firebaseService = FirebaseService.shared

    // MARK: - Computed Properties
    var canSendMessage: Bool {
        !inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty && !isSendingMessage
    }

    var hasMessages: Bool {
        !messages.isEmpty
    }

    // MARK: - Initialization
    init(minute: Minute, storageService: StorageService = .shared) {
        self.minute = minute
        self.storageService = storageService
    }

    // MARK: - Data Loading
    func loadMessages() async {
        do {
            messages = try storageService.fetchChatMessages(for: minute.id)
            if messages.isEmpty {
                await generateSuggestedActions()
            }
        } catch {
            errorMessage = "Failed to load messages: \(error.localizedDescription)"
            print("Error loading messages: \(error)")
        }
    }

    // MARK: - Message Sending
    func sendMessage() async {
        let messageText = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !messageText.isEmpty else { return }

        isSendingMessage = true
        inputText = "" // Clear input immediately

        // Create user message
        let userMessage = ChatMessage(
            type: .user,
            content: messageText
        )
        userMessage.minute = minute

        do {
            // Save user message
            try storageService.saveChatMessage(userMessage)
            messages.append(userMessage)

            // Get AI response
            let aiResponse = try await getAIResponse(for: messageText)

            // Create AI message
            let aiMessage = ChatMessage(
                type: .ai,
                content: aiResponse
            )
            aiMessage.minute = minute

            // Save AI message
            try storageService.saveChatMessage(aiMessage)
            messages.append(aiMessage)

        } catch {
            errorMessage = "Failed to send message: \(error.localizedDescription)"
            print("Error sending message: \(error)")
        }

        isSendingMessage = false
    }

    func sendSuggestedAction(_ action: SuggestedAction) async {
        inputText = action.prompt
        await sendMessage()
    }

    // MARK: - AI Integration
    private func getAIResponse(for message: String) async throws -> String {
        // Prepare transcript text if available
        var transcriptText: String?
        if let transcript = minute.transcript {
            transcriptText = transcript.entries.map { entry in
                "\(entry.speakerName) (\(entry.timestampDisplay)): \(entry.text)"
            }.joined(separator: "\n\n")
        }

        // Prepare notes text if available
        let notesText = minute.notes?.markdown

        // Build conversation history for Firebase function
        let conversationHistory = messages.suffix(10).map { msg in
            ["type": msg.type == .user ? "user" : "ai", "content": msg.content]
        }

        // Call Firebase Cloud Function
        let response = try await firebaseService.chat(
            transcript: transcriptText,
            notes: notesText,
            messages: conversationHistory,
            question: message
        )

        return response
    }

    // MARK: - Suggested Actions
    private func generateSuggestedActions() async {
        // TODO: Generate these dynamically based on meeting content in Phase 4
        suggestedActions = [
            SuggestedAction(
                id: UUID().uuidString,
                label: "Summarize",
                prompt: "Can you provide a summary of this meeting?"
            ),
            SuggestedAction(
                id: UUID().uuidString,
                label: "Action Items",
                prompt: "What are the action items from this meeting?"
            ),
            SuggestedAction(
                id: UUID().uuidString,
                label: "Key Decisions",
                prompt: "What were the key decisions made in this meeting?"
            )
        ]
    }

    // MARK: - Message Management
    func deleteMessage(_ message: ChatMessage) async {
        do {
            try storageService.deleteChatMessage(message)
            messages.removeAll { $0.id == message.id }
        } catch {
            errorMessage = "Failed to delete message: \(error.localizedDescription)"
            print("Error deleting message: \(error)")
        }
    }

    func clearAllMessages() async {
        for message in messages {
            try? storageService.deleteChatMessage(message)
        }
        messages = []
        await generateSuggestedActions()
    }

    // MARK: - Helper Methods
    func formatTimestamp(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
}
