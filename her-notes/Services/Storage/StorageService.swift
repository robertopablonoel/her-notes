//
//  StorageService.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation
import SwiftData

/// Service responsible for managing SwiftData persistence
@MainActor
final class StorageService {
    static let shared = StorageService()

    let modelContainer: ModelContainer
    var modelContext: ModelContext {
        modelContainer.mainContext
    }

    private init() {
        do {
            // Configure the schema with all model types
            let schema = Schema([
                Minute.self,
                ChatMessage.self
            ])

            // Configure model container
            let modelConfiguration = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false
            )

            modelContainer = try ModelContainer(
                for: schema,
                configurations: [modelConfiguration]
            )
        } catch {
            fatalError("Could not initialize ModelContainer: \(error)")
        }
    }

    // MARK: - Minute Operations

    func saveMinute(_ minute: Minute) throws {
        modelContext.insert(minute)
        try modelContext.save()
    }

    func fetchAllMinutes() throws -> [Minute] {
        let descriptor = FetchDescriptor<Minute>(
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func fetchMinute(by id: String) throws -> Minute? {
        let descriptor = FetchDescriptor<Minute>(
            predicate: #Predicate { $0.id == id }
        )
        return try modelContext.fetch(descriptor).first
    }

    func updateMinute(_ minute: Minute) throws {
        try modelContext.save()
    }

    func deleteMinute(_ minute: Minute) throws {
        modelContext.delete(minute)
        try modelContext.save()
    }

    func searchMinutes(query: String) throws -> [Minute] {
        let descriptor = FetchDescriptor<Minute>(
            predicate: #Predicate { minute in
                minute.title.localizedStandardContains(query)
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    func filterMinutes(by tags: [String]) throws -> [Minute] {
        let descriptor = FetchDescriptor<Minute>(
            predicate: #Predicate { minute in
                !minute.tags.filter { tags.contains($0) }.isEmpty
            },
            sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
        )
        return try modelContext.fetch(descriptor)
    }

    // MARK: - Chat Message Operations

    func saveChatMessage(_ message: ChatMessage) throws {
        modelContext.insert(message)
        try modelContext.save()
    }

    func fetchChatMessages(for minute: Minute) throws -> [ChatMessage] {
        let minuteId = minute.id
        let descriptor = FetchDescriptor<ChatMessage>(
            predicate: #Predicate { $0.minute?.id == minuteId },
            sortBy: [SortDescriptor(\.timestamp, order: .forward)]
        )
        return try modelContext.fetch(descriptor)
    }

    func deleteChatMessage(_ message: ChatMessage) throws {
        modelContext.delete(message)
        try modelContext.save()
    }

    // MARK: - Utility Methods

    func clearAllData() throws {
        try modelContext.delete(model: Minute.self)
        try modelContext.delete(model: ChatMessage.self)
        try modelContext.save()
    }
}
