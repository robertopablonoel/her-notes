//
//  MinuteRepository.swift
//  her-notes
//
//  Repository pattern for Minute data access
//  Benefits: Caching, offline support, business logic separation
//

import Foundation

/// Protocol for minute repository operations
protocol MinuteRepositoryProtocol {
    func getAll() async throws -> [Minute]
    func getById(_ id: String) async throws -> Minute?
    func save(_ minute: Minute) async throws
    func update(_ minute: Minute) async throws
    func delete(_ minute: Minute) async throws
    func search(query: String) async throws -> [Minute]
    func filter(by tags: [String]) async throws -> [Minute]
}

/// Repository implementation with caching support
@MainActor
final class MinuteRepository: MinuteRepositoryProtocol {
    private let storageService: StorageServiceProtocol
    private let logger = AppLogger.shared

    // Simple in-memory cache
    private var cache: [String: Minute] = [:]
    private var cacheTimestamp: Date?
    private let cacheExpirationInterval: TimeInterval

    init(
        storageService: StorageServiceProtocol? = nil,
        cacheExpirationInterval: TimeInterval = EnvironmentConfig.current.cacheExpirationSeconds
    ) {
        self.storageService = storageService ?? DependencyContainer.shared.storageService
        self.cacheExpirationInterval = cacheExpirationInterval
    }

    // MARK: - Public API

    func getAll() async throws -> [Minute] {
        logger.debug("Repository: Fetching all minutes")

        // Check cache validity
        if let cacheTimestamp = cacheTimestamp,
           Date().timeIntervalSince(cacheTimestamp) < cacheExpirationInterval,
           !cache.isEmpty {
            logger.debug("Repository: Returning cached minutes")
            return Array(cache.values).sorted { $0.createdAt > $1.createdAt }
        }

        // Fetch from storage
        let minutes = try storageService.fetchAllMinutes()

        // Update cache
        cache = Dictionary(uniqueKeysWithValues: minutes.map { ($0.id, $0) })
        cacheTimestamp = Date()

        return minutes
    }

    func getById(_ id: String) async throws -> Minute? {
        logger.debug("Repository: Fetching minute by id: \(id)")

        // Check cache first
        if let cached = cache[id] {
            logger.debug("Repository: Returning cached minute")
            return cached
        }

        // Fetch from storage
        if let minute = try storageService.fetchMinute(by: id) {
            cache[id] = minute
            return minute
        }

        return nil
    }

    func save(_ minute: Minute) async throws {
        logger.debug("Repository: Saving minute")
        try storageService.saveMinute(minute)

        // Update cache
        cache[minute.id] = minute
        invalidateCache()
    }

    func update(_ minute: Minute) async throws {
        logger.debug("Repository: Updating minute")
        try storageService.updateMinute(minute)

        // Update cache
        cache[minute.id] = minute
        invalidateCache()
    }

    func delete(_ minute: Minute) async throws {
        logger.debug("Repository: Deleting minute")
        try storageService.deleteMinute(minute)

        // Remove from cache
        cache.removeValue(forKey: minute.id)
        invalidateCache()
    }

    func search(query: String) async throws -> [Minute] {
        logger.debug("Repository: Searching minutes with query: \(query)")

        // For search, always fetch fresh data
        guard let storageService = storageService as? StorageService else {
            // If protocol doesn't support search, filter cached results
            return cache.values.filter { minute in
                minute.title.localizedCaseInsensitiveContains(query)
            }.sorted { $0.createdAt > $1.createdAt }
        }

        return try storageService.searchMinutes(query: query)
    }

    func filter(by tags: [String]) async throws -> [Minute] {
        logger.debug("Repository: Filtering minutes by tags: \(tags)")

        // For filtering, always fetch fresh data
        guard let storageService = storageService as? StorageService else {
            // If protocol doesn't support filter, filter cached results
            return cache.values.filter { minute in
                !minute.tags.filter { tags.contains($0) }.isEmpty
            }.sorted { $0.createdAt > $1.createdAt }
        }

        return try storageService.filterMinutes(by: tags)
    }

    // MARK: - Cache Management

    func invalidateCache() {
        cacheTimestamp = nil
    }

    func clearCache() {
        cache.removeAll()
        cacheTimestamp = nil
        logger.debug("Repository: Cache cleared")
    }
}
