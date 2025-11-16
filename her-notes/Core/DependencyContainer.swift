//
//  DependencyContainer.swift
//  her-notes
//
//  Dependency Injection container for managing service dependencies
//  Benefits: Testability, flexibility, clear dependencies
//

import Foundation

/// Main dependency container
@MainActor
final class DependencyContainer {
    static let shared = DependencyContainer()

    // MARK: - Services

    private(set) lazy var storageService: StorageServiceProtocol = {
        StorageService.shared
    }()

    private(set) lazy var aiService: AIServiceProtocol = {
        FirebaseAIService()
    }()

    private(set) lazy var featureFlags: FeatureFlagService = {
        FeatureFlagService.shared
    }()

    private(set) lazy var logger: LoggerProtocol = {
        AppLogger.shared
    }()

    // MARK: - Repositories

    private(set) lazy var minuteRepository: MinuteRepositoryProtocol = {
        MinuteRepository(storageService: storageService)
    }()

    // MARK: - Initialization

    private init() {}

    // MARK: - Testing Support

    /// Replace services for testing
    func setStorageService(_ service: StorageServiceProtocol) {
        self.storageService = service
    }

    func setAIService(_ service: AIServiceProtocol) {
        self.aiService = service
    }

    func setMinuteRepository(_ repository: MinuteRepositoryProtocol) {
        self.minuteRepository = repository
    }

    /// Reset to default services (useful for tests)
    func reset() {
        // Reinitialize services
    }
}

// MARK: - ViewModels with DI

/// Base class for ViewModels with dependency injection
class BaseViewModel {
    let dependencies: DependencyContainer

    init(dependencies: DependencyContainer = .shared) {
        self.dependencies = dependencies
    }
}
