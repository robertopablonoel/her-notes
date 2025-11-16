//
//  Environment.swift
//  her-notes
//
//  Environment configuration for dev/staging/production
//  Prevents accidental production changes, allows safe testing
//

import Foundation

/// Application environment
enum AppEnvironment: String {
    case development = "dev"
    case staging = "staging"
    case production = "prod"

    /// Current environment
    static var current: AppEnvironment {
        #if DEBUG
        return .development
        #else
        // Check for staging build (could use build configuration)
        if let env = ProcessInfo.processInfo.environment["APP_ENV"],
           let appEnv = AppEnvironment(rawValue: env) {
            return appEnv
        }
        return .production
        #endif
    }

    var isProduction: Bool {
        self == .production
    }

    var isDevelopment: Bool {
        self == .development
    }
}

/// Environment-specific configuration
struct EnvironmentConfig {
    let environment: AppEnvironment

    // MARK: - API Configuration

    var apiBaseURL: String {
        switch environment {
        case .development:
            return "http://localhost:5001/her-notes-app/us-central1"
        case .staging:
            return "https://staging-her-notes-app.cloudfunctions.net"
        case .production:
            return "https://us-central1-her-notes-app.cloudfunctions.net"
        }
    }

    // MARK: - Firebase Configuration

    var firebaseProjectId: String {
        switch environment {
        case .development, .staging:
            return "her-notes-app-dev"
        case .production:
            return "her-notes-app"
        }
    }

    // MARK: - Feature Defaults

    var enableAnalytics: Bool {
        environment.isProduction
    }

    var enableCrashReporting: Bool {
        environment.isProduction
    }

    var verboseLogging: Bool {
        !environment.isProduction
    }

    // MARK: - Rate Limiting

    var maxRequestsPerMinute: Int {
        switch environment {
        case .development:
            return 100
        case .staging:
            return 60
        case .production:
            return 30
        }
    }

    // MARK: - Cache Configuration

    var cacheExpirationSeconds: TimeInterval {
        switch environment {
        case .development:
            return 60 // 1 minute for quick testing
        case .staging:
            return 300 // 5 minutes
        case .production:
            return 3600 // 1 hour
        }
    }

    // MARK: - Singleton

    static let current = EnvironmentConfig(environment: .current)
}
