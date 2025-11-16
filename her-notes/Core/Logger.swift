//
//  Logger.swift
//  her-notes
//
//  Centralized logging system
//  Benefits: Easy debugging, crash reporting integration, production logging control
//

import Foundation
import os.log

/// Log levels
enum LogLevel: Int, Comparable {
    case verbose = 0
    case debug = 1
    case info = 2
    case warning = 3
    case error = 4

    var emoji: String {
        switch self {
        case .verbose: return "💬"
        case .debug: return "🔍"
        case .info: return "ℹ️"
        case .warning: return "⚠️"
        case .error: return "❌"
        }
    }

    static func < (lhs: LogLevel, rhs: LogLevel) -> Bool {
        lhs.rawValue < rhs.rawValue
    }
}

/// Logger protocol
protocol LoggerProtocol {
    func log(_ message: String, level: LogLevel, file: String, function: String, line: Int)
    func verbose(_ message: String, file: String, function: String, line: Int)
    func debug(_ message: String, file: String, function: String, line: Int)
    func info(_ message: String, file: String, function: String, line: Int)
    func warning(_ message: String, file: String, function: String, line: Int)
    func error(_ message: String, file: String, function: String, line: Int)
}

/// Main logger implementation
@MainActor
final class AppLogger: LoggerProtocol {
    static let shared = AppLogger()

    private let subsystem = Bundle.main.bundleIdentifier ?? "her-notes"
    private let osLog: OSLog

    #if DEBUG
    private let minimumLevel: LogLevel = .verbose
    #else
    private let minimumLevel: LogLevel = .info
    #endif

    private init() {
        self.osLog = OSLog(subsystem: subsystem, category: "app")
    }

    // MARK: - Public API

    func log(
        _ message: String,
        level: LogLevel = .info,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        guard level >= minimumLevel else { return }

        let fileName = (file as NSString).lastPathComponent
        let formattedMessage = "\(level.emoji) [\(fileName):\(line)] \(function) - \(message)"

        // Console output
        print(formattedMessage)

        // OS Log (for Instruments, Console.app)
        let osLogType: OSLogType = {
            switch level {
            case .verbose, .debug: return .debug
            case .info: return .info
            case .warning: return .default
            case .error: return .error
            }
        }()

        os_log("%{public}@", log: osLog, type: osLogType, formattedMessage)

        // TODO: Send to crash reporting service (Crashlytics, Sentry, etc.)
        if level == .error {
            // Record error for crash reporting
        }
    }

    func verbose(
        _ message: String,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(message, level: .verbose, file: file, function: function, line: line)
    }

    func debug(
        _ message: String,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(message, level: .debug, file: file, function: function, line: line)
    }

    func info(
        _ message: String,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(message, level: .info, file: file, function: function, line: line)
    }

    func warning(
        _ message: String,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(message, level: .warning, file: file, function: function, line: line)
    }

    func error(
        _ message: String,
        file: String = #file,
        function: String = #function,
        line: Int = #line
    ) {
        log(message, level: .error, file: file, function: function, line: line)
    }
}

// MARK: - Global Logger Access

let logger = AppLogger.shared
