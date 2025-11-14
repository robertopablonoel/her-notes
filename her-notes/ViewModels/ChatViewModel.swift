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
    // TODO: Add AIService in Phase 4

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
            messages = try storageService.fetchChatMessages(for: minute)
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

    // MARK: - AI Integration (Placeholder)
    private func getAIResponse(for message: String) async throws -> String {
        // TODO: Implement in Phase 4 with AIService
        // For now, return a placeholder response

        // Simulate network delay
        try await Task.sleep(for: .seconds(1))

        // Generate context-aware placeholder response
        if message.lowercased().contains("summary") || message.lowercased().contains("summarize") {
            return "Based on the meeting notes, here's a summary:\n\n• Main topics discussed\n• Key decisions made\n• Action items assigned\n\nThis is a placeholder response. AI integration will be implemented in Phase 4."
        } else if message.lowercased().contains("action") {
            return "Here are the action items from this meeting:\n\n1. Follow up on project timeline\n2. Schedule next meeting\n3. Review documentation\n\nThis is a placeholder response. AI integration will be implemented in Phase 4."
        } else {
            return "I understand your question: \"\(message)\"\n\nThis is a placeholder response. Full AI chat functionality will be implemented in Phase 4 with access to your meeting transcript and notes."
        }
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
