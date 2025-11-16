//
//  FeatureFlags.swift
//  her-notes
//
//  Feature flag system for enabling/disabling features without deployments
//  Supports: Remote config, A/B testing, gradual rollouts
//

import Foundation

/// Available feature flags
enum FeatureFlag: String, CaseIterable {
    // Core Features
    case chatEnabled = "chat_enabled"
    case transcriptionEnabled = "transcription_enabled"
    case summarizationEnabled = "summarization_enabled"

    // New Features (can be toggled on/off)
    case speakerDiarization = "speaker_diarization"
    case realtimeTranscription = "realtime_transcription"
    case multiLanguageSupport = "multi_language_support"
    case voiceCommands = "voice_commands"
    case cloudSync = "cloud_sync"

    // Experimental
    case betaFeatures = "beta_features"
    case debugMode = "debug_mode"

    /// Default value for the flag
    var defaultValue: Bool {
        switch self {
        case .chatEnabled, .transcriptionEnabled, .summarizationEnabled:
            return true
        case .debugMode:
            #if DEBUG
            return true
            #else
            return false
            #endif
        default:
            return false
        }
    }
}

/// Feature flag service
@MainActor
final class FeatureFlagService {
    static let shared = FeatureFlagService()

    private var flags: [FeatureFlag: Bool] = [:]
    private let defaults = UserDefaults.standard

    private init() {
        loadFlags()
    }

    // MARK: - Public API

    /// Check if a feature is enabled
    func isEnabled(_ flag: FeatureFlag) -> Bool {
        return flags[flag] ?? flag.defaultValue
    }

    /// Enable a feature
    func enable(_ flag: FeatureFlag) {
        setFlag(flag, enabled: true)
    }

    /// Disable a feature
    func disable(_ flag: FeatureFlag) {
        setFlag(flag, enabled: false)
    }

    /// Toggle a feature
    func toggle(_ flag: FeatureFlag) {
        setFlag(flag, enabled: !isEnabled(flag))
    }

    /// Reset all flags to defaults
    func resetToDefaults() {
        flags.removeAll()
        FeatureFlag.allCases.forEach { flag in
            flags[flag] = flag.defaultValue
        }
        saveFlags()
    }

    // MARK: - Remote Config (Future Enhancement)

    /// Fetch flags from remote config (Firebase Remote Config, etc.)
    func fetchRemoteFlags() async {
        // TODO: Implement Firebase Remote Config
        // This allows changing flags without app updates
    }

    // MARK: - Private Methods

    private func setFlag(_ flag: FeatureFlag, enabled: Bool) {
        flags[flag] = enabled
        saveFlags()
        NotificationCenter.default.post(
            name: .featureFlagChanged,
            object: nil,
            userInfo: ["flag": flag, "enabled": enabled]
        )
    }

    private func loadFlags() {
        FeatureFlag.allCases.forEach { flag in
            if let saved = defaults.object(forKey: "feature_\(flag.rawValue)") as? Bool {
                flags[flag] = saved
            } else {
                flags[flag] = flag.defaultValue
            }
        }
    }

    private func saveFlags() {
        flags.forEach { flag, enabled in
            defaults.set(enabled, forKey: "feature_\(flag.rawValue)")
        }
    }
}

// MARK: - Notification

extension Notification.Name {
    static let featureFlagChanged = Notification.Name("featureFlagChanged")
}

// MARK: - SwiftUI Helpers

import SwiftUI

struct FeatureGate<Content: View>: View {
    let flag: FeatureFlag
    let content: Content

    init(_ flag: FeatureFlag, @ViewBuilder content: () -> Content) {
        self.flag = flag
        self.content = content()
    }

    var body: some View {
        if FeatureFlagService.shared.isEnabled(flag) {
            content
        }
    }
}
