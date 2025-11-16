//
//  StorageServiceProtocol.swift
//  her-notes
//
//  Protocol for data persistence - allows swapping SwiftData for Core Data, Realm, etc.
//

import Foundation

/// Protocol for data persistence operations
protocol StorageServiceProtocol {
    // MARK: - Minute Operations
    func saveMinute(_ minute: Minute) throws
    func fetchAllMinutes() throws -> [Minute]
    func fetchMinute(by id: String) throws -> Minute?
    func updateMinute(_ minute: Minute) throws
    func deleteMinute(_ minute: Minute) throws

    // MARK: - Chat Operations
    func saveChatMessage(_ message: ChatMessage) throws
    func fetchChatMessages(for minuteId: String) throws -> [ChatMessage]
    func deleteChatMessage(_ message: ChatMessage) throws
}

/// Extended protocol for advanced storage features
/// Note: Not all implementations may support these
protocol AdvancedStorageServiceProtocol: StorageServiceProtocol {
    func searchMinutes(query: String) throws -> [Minute]
    func filterMinutes(by tags: [String]) throws -> [Minute]
    func clearAllData() throws
}

// MARK: - Error Types

enum StorageError: LocalizedError {
    case saveFailed(reason: String)
    case fetchFailed(reason: String)
    case deleteFailed(reason: String)
    case notFound(id: String)
    case invalidData

    var errorDescription: String? {
        switch self {
        case .saveFailed(let reason):
            return "Failed to save: \(reason)"
        case .fetchFailed(let reason):
            return "Failed to fetch: \(reason)"
        case .deleteFailed(let reason):
            return "Failed to delete: \(reason)"
        case .notFound(let id):
            return "Item not found: \(id)"
        case .invalidData:
            return "Invalid data format"
        }
    }
}
