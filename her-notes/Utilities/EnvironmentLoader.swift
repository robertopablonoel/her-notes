//
//  EnvironmentLoader.swift
//  her-notes
//
//  Created by Claude on 11/14/25.
//

import Foundation

/// Loads environment variables from .env file
enum EnvironmentLoader {
    private static var loadedValues: [String: String] = [:]
    private static var hasLoaded = false

    /// Load environment variables from .env file in the app bundle
    static func load() {
        guard !hasLoaded else { return }
        hasLoaded = true

        // Try to find .env file in bundle
        guard let envPath = Bundle.main.path(forResource: ".env", ofType: nil) else {
            print("⚠️  .env file not found in bundle")
            return
        }

        do {
            let content = try String(contentsOfFile: envPath, encoding: .utf8)
            let lines = content.components(separatedBy: .newlines)

            for line in lines {
                // Skip empty lines and comments
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.isEmpty || trimmed.hasPrefix("#") {
                    continue
                }

                // Parse KEY=VALUE
                let parts = trimmed.components(separatedBy: "=")
                if parts.count >= 2 {
                    let key = parts[0].trimmingCharacters(in: .whitespaces)
                    let value = parts[1...].joined(separator: "=").trimmingCharacters(in: .whitespaces)
                    loadedValues[key] = value
                    print("✅ Loaded env var: \(key)")
                }
            }

            print("✅ Successfully loaded \(loadedValues.count) environment variables")
        } catch {
            print("❌ Failed to load .env file: \(error)")
        }
    }

    /// Get environment variable value
    static func get(_ key: String) -> String? {
        if !hasLoaded {
            load()
        }
        return loadedValues[key]
    }
}
