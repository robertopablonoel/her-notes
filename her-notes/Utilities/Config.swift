//
//  Config.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

/// Central configuration for API keys, endpoints, and app settings
enum Config {
    // MARK: - Environment
    enum Environment {
        case development
        case staging
        case production

        static var current: Environment {
            #if DEBUG
            return .development
            #else
            return .production
            #endif
        }
    }

    // MARK: - API Configuration
    enum API {
        /// Base URL for backend API
        static var baseURL: String {
            switch Environment.current {
            case .development:
                return ProcessInfo.processInfo.environment["API_BASE_URL_DEV"] ?? "http://localhost:3000/api/v1"
            case .staging:
                return ProcessInfo.processInfo.environment["API_BASE_URL_STAGING"] ?? "https://staging-api.her-notes.com/api/v1"
            case .production:
                return ProcessInfo.processInfo.environment["API_BASE_URL_PROD"] ?? "https://api.her-notes.com/api/v1"
            }
        }

        /// API timeout interval in seconds
        static let timeoutInterval: TimeInterval = 30.0

        /// Maximum retry attempts for failed requests
        static let maxRetryAttempts: Int = 3
    }

    // MARK: - Transcription Service
    enum Transcription {
        /// AssemblyAI API Key
        static var apiKey: String {
            ProcessInfo.processInfo.environment["ASSEMBLYAI_API_KEY"] ?? ""
        }

        /// Base URL for AssemblyAI
        static let baseURL = "https://api.assemblyai.com/v2"

        /// Enable speaker diarization
        static let enableSpeakerLabels = true

        /// Enable auto chapters
        static let enableAutoChapters = true

        /// Enable entity detection
        static let enableEntityDetection = true
    }

    // MARK: - AI Service
    enum AI {
        enum Provider {
            case openai
            case anthropic
            case custom

            static var current: Provider {
                if let provider = ProcessInfo.processInfo.environment["AI_PROVIDER"] {
                    switch provider.lowercased() {
                    case "openai": return .openai
                    case "anthropic": return .anthropic
                    default: return .custom
                    }
                }
                return .openai // Default
            }
        }

        /// OpenAI API Key - DEPRECATED: Now managed in Firebase Cloud Functions
        /// All AI operations go through Firebase backend, not direct API calls
        static var openAIKey: String {
            // This is kept for backwards compatibility but is not actively used
            // The app uses Firebase Cloud Functions which store the key securely in Secret Manager
            if let key = EnvironmentLoader.get("OPENAI_API_KEY"), !key.isEmpty {
                return key
            }
            return ProcessInfo.processInfo.environment["OPENAI_API_KEY"] ?? ""
        }

        /// Anthropic API Key
        static var anthropicKey: String {
            ProcessInfo.processInfo.environment["ANTHROPIC_API_KEY"] ?? ""
        }

        /// OpenAI model to use
        static let openAIModel = "gpt-4-turbo-preview"

        /// Anthropic model to use
        static let anthropicModel = "claude-3-opus-20240229"

        /// Maximum tokens for AI responses
        static let maxTokens = 4000

        /// Temperature for AI responses (0.0 - 1.0)
        static let temperature = 0.7
    }

    // MARK: - Firebase (if using Firebase backend)
    enum Firebase {
        static var projectId: String {
            ProcessInfo.processInfo.environment["FIREBASE_PROJECT_ID"] ?? ""
        }

        static var apiKey: String {
            ProcessInfo.processInfo.environment["FIREBASE_API_KEY"] ?? ""
        }

        static var storageBucket: String {
            ProcessInfo.processInfo.environment["FIREBASE_STORAGE_BUCKET"] ?? ""
        }
    }

    // MARK: - Audio Settings
    enum Audio {
        /// Maximum recording duration in seconds (default: 2 hours)
        static let maxRecordingDuration: TimeInterval = 7200

        /// Audio quality setting
        enum Quality: String {
            case low = "low"
            case medium = "medium"
            case high = "high"

            var sampleRate: Double {
                switch self {
                case .low: return 16000
                case .medium: return 22050
                case .high: return 44100
                }
            }

            var bitRate: Int {
                switch self {
                case .low: return 32000
                case .medium: return 64000
                case .high: return 128000
                }
            }
        }

        static let quality: Quality = .medium

        /// Supported audio file formats
        static let supportedFormats: [String] = ["m4a", "mp3", "wav", "aac", "flac"]

        /// Maximum file size for uploads (500 MB)
        static let maxFileSizeBytes: Int64 = 500 * 1024 * 1024
    }

    // MARK: - Storage Settings
    enum Storage {
        /// Directory name for audio files
        static let audioDirectory = "AudioFiles"

        /// Directory name for temporary files
        static let tempDirectory = "Temp"

        /// Maximum cache size in bytes (100 MB)
        static let maxCacheSize: Int64 = 100 * 1024 * 1024
    }

    // MARK: - Features
    enum Features {
        /// Enable YouTube import feature
        static let enableYouTubeImport = true

        /// Enable chat feature
        static let enableChat = true

        /// Enable offline mode
        static let enableOfflineMode = false

        /// Enable analytics
        static let enableAnalytics = false
    }

    // MARK: - App Info
    enum App {
        static var version: String {
            Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0.0"
        }

        static var build: String {
            Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "1"
        }

        static var displayName: String {
            Bundle.main.infoDictionary?["CFBundleDisplayName"] as? String ?? "her-notes"
        }
    }

    // MARK: - Helper Methods
    static func validateConfiguration() -> [String] {
        var missingKeys: [String] = []

        // Check required API keys
        if Transcription.apiKey.isEmpty {
            missingKeys.append("ASSEMBLYAI_API_KEY")
        }

        if AI.Provider.current == .openai && AI.openAIKey.isEmpty {
            missingKeys.append("OPENAI_API_KEY")
        }

        if AI.Provider.current == .anthropic && AI.anthropicKey.isEmpty {
            missingKeys.append("ANTHROPIC_API_KEY")
        }

        return missingKeys
    }

    static func printConfiguration() {
        print("=== her-notes Configuration ===")
        print("Environment: \(Environment.current)")
        print("App Version: \(App.version) (\(App.build))")
        print("API Base URL: \(API.baseURL)")
        print("AI Provider: \(AI.Provider.current)")
        print("Audio Quality: \(Audio.quality.rawValue)")
        print("Features:")
        print("  - YouTube Import: \(Features.enableYouTubeImport)")
        print("  - Chat: \(Features.enableChat)")
        print("  - Offline Mode: \(Features.enableOfflineMode)")
        print("===============================")
    }
}
