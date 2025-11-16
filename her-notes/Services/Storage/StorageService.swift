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
final class StorageService: AdvancedStorageServiceProtocol {
    static let shared = StorageService()
    private let logger = AppLogger.shared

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
        do {
            logger.debug("Saving minute: \(minute.title)")
            modelContext.insert(minute)
            try modelContext.save()
            logger.info("Successfully saved minute: \(minute.id)")
        } catch {
            logger.error("Failed to save minute: \(error.localizedDescription)")
            throw StorageError.saveFailed(reason: error.localizedDescription)
        }
    }

    func fetchAllMinutes() throws -> [Minute] {
        do {
            logger.debug("Fetching all minutes")
            let descriptor = FetchDescriptor<Minute>(
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            let minutes = try modelContext.fetch(descriptor)
            logger.info("Fetched \(minutes.count) minutes")
            return minutes
        } catch {
            logger.error("Failed to fetch minutes: \(error.localizedDescription)")
            throw StorageError.fetchFailed(reason: error.localizedDescription)
        }
    }

    func fetchMinute(by id: String) throws -> Minute? {
        do {
            logger.debug("Fetching minute by id: \(id)")
            let descriptor = FetchDescriptor<Minute>(
                predicate: #Predicate { $0.id == id }
            )
            let minute = try modelContext.fetch(descriptor).first
            if minute == nil {
                logger.warning("Minute not found: \(id)")
            }
            return minute
        } catch {
            logger.error("Failed to fetch minute: \(error.localizedDescription)")
            throw StorageError.fetchFailed(reason: error.localizedDescription)
        }
    }

    func updateMinute(_ minute: Minute) throws {
        do {
            logger.debug("Updating minute: \(minute.id)")
            try modelContext.save()
            logger.info("Successfully updated minute: \(minute.id)")
        } catch {
            logger.error("Failed to update minute: \(error.localizedDescription)")
            throw StorageError.saveFailed(reason: error.localizedDescription)
        }
    }

    func deleteMinute(_ minute: Minute) throws {
        do {
            logger.debug("Deleting minute: \(minute.id)")
            modelContext.delete(minute)
            try modelContext.save()
            logger.info("Successfully deleted minute: \(minute.id)")
        } catch {
            logger.error("Failed to delete minute: \(error.localizedDescription)")
            throw StorageError.deleteFailed(reason: error.localizedDescription)
        }
    }

    func searchMinutes(query: String) throws -> [Minute] {
        do {
            logger.debug("Searching minutes with query: \(query)")
            let descriptor = FetchDescriptor<Minute>(
                predicate: #Predicate { minute in
                    minute.title.localizedStandardContains(query)
                },
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            let results = try modelContext.fetch(descriptor)
            logger.info("Found \(results.count) minutes matching query")
            return results
        } catch {
            logger.error("Failed to search minutes: \(error.localizedDescription)")
            throw StorageError.fetchFailed(reason: error.localizedDescription)
        }
    }

    func filterMinutes(by tags: [String]) throws -> [Minute] {
        do {
            logger.debug("Filtering minutes by tags: \(tags)")
            let descriptor = FetchDescriptor<Minute>(
                predicate: #Predicate { minute in
                    !minute.tags.filter { tags.contains($0) }.isEmpty
                },
                sortBy: [SortDescriptor(\.createdAt, order: .reverse)]
            )
            let results = try modelContext.fetch(descriptor)
            logger.info("Found \(results.count) minutes with specified tags")
            return results
        } catch {
            logger.error("Failed to filter minutes: \(error.localizedDescription)")
            throw StorageError.fetchFailed(reason: error.localizedDescription)
        }
    }

    // MARK: - Chat Message Operations

    func saveChatMessage(_ message: ChatMessage) throws {
        do {
            logger.debug("Saving chat message")
            modelContext.insert(message)
            try modelContext.save()
            logger.info("Successfully saved chat message")
        } catch {
            logger.error("Failed to save chat message: \(error.localizedDescription)")
            throw StorageError.saveFailed(reason: error.localizedDescription)
        }
    }

    func fetchChatMessages(for minuteId: String) throws -> [ChatMessage] {
        do {
            logger.debug("Fetching chat messages for minute: \(minuteId)")
            let descriptor = FetchDescriptor<ChatMessage>(
                predicate: #Predicate { $0.minute?.id == minuteId },
                sortBy: [SortDescriptor(\.timestamp, order: .forward)]
            )
            let messages = try modelContext.fetch(descriptor)
            logger.info("Fetched \(messages.count) chat messages")
            return messages
        } catch {
            logger.error("Failed to fetch chat messages: \(error.localizedDescription)")
            throw StorageError.fetchFailed(reason: error.localizedDescription)
        }
    }

    func deleteChatMessage(_ message: ChatMessage) throws {
        do {
            logger.debug("Deleting chat message")
            modelContext.delete(message)
            try modelContext.save()
            logger.info("Successfully deleted chat message")
        } catch {
            logger.error("Failed to delete chat message: \(error.localizedDescription)")
            throw StorageError.deleteFailed(reason: error.localizedDescription)
        }
    }

    // MARK: - Utility Methods

    func clearAllData() throws {
        try modelContext.delete(model: Minute.self)
        try modelContext.delete(model: ChatMessage.self)
        try modelContext.save()
    }
}
