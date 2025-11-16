//
//  ErrorHandler.swift
//  her-notes
//
//  Centralized error handling system
//  Benefits: Consistent error presentation, logging, recovery strategies
//

import Foundation
import SwiftUI

/// Base protocol for all app errors
protocol AppError: LocalizedError {
    var title: String { get }
    var message: String { get }
    var severity: ErrorSeverity { get }
    var recoveryOptions: [ErrorRecoveryOption] { get }
}

/// Error severity levels
enum ErrorSeverity {
    case info       // Informational, non-blocking
    case warning    // Something went wrong but app can continue
    case error      // Significant error, feature may not work
    case critical   // Critical error, app may be unstable

    var logLevel: LogLevel {
        switch self {
        case .info: return .info
        case .warning: return .warning
        case .error: return .error
        case .critical: return .error
        }
    }
}

/// Recovery options for errors
enum ErrorRecoveryOption {
    case retry
    case cancel
    case contactSupport
    case viewLogs
    case goToSettings

    var title: String {
        switch self {
        case .retry: return "Retry"
        case .cancel: return "Cancel"
        case .contactSupport: return "Contact Support"
        case .viewLogs: return "View Logs"
        case .goToSettings: return "Settings"
        }
    }
}

/// Centralized error handler
@MainActor
final class ErrorHandler: ObservableObject {
    static let shared = ErrorHandler()

    @Published var currentError: (any AppError)?
    @Published var isShowingError = false

    private let logger = AppLogger.shared

    private init() {}

    // MARK: - Public API

    /// Handle an error with logging and optional user presentation
    func handle(_ error: Error, file: String = #file, function: String = #function, line: Int = #line) {
        let fileName = (file as NSString).lastPathComponent

        // Log the error
        if let appError = error as? AppError {
            logger.log(
                "[\(appError.title)] \(appError.message)",
                level: appError.severity.logLevel,
                file: file,
                function: function,
                line: line
            )

            // Show to user if significant
            if appError.severity == .error || appError.severity == .critical {
                presentError(appError)
            }
        } else {
            // Generic error
            logger.error("Unhandled error: \(error.localizedDescription)", file: file, function: function, line: line)
        }

        // TODO: Send to crash reporting service
        if (error as? AppError)?.severity == .critical {
            // Record critical error for crash reporting
        }
    }

    /// Present error to user
    func presentError(_ error: any AppError) {
        currentError = error
        isShowingError = true
    }

    /// Dismiss current error
    func dismissError() {
        isShowingError = false
        currentError = nil
    }

    /// Convert standard errors to app errors
    func appError(from error: Error) -> any AppError {
        if let appError = error as? AppError {
            return appError
        } else if let storageError = error as? StorageError {
            return StorageAppError(storageError: storageError)
        } else if let aiError = error as? AIServiceError {
            return AIAppError(aiError: aiError)
        } else {
            return GenericAppError(underlyingError: error)
        }
    }
}

// MARK: - Concrete Error Types

/// Generic app error wrapper
struct GenericAppError: AppError {
    let underlyingError: Error

    var title: String { "Error" }
    var message: String { underlyingError.localizedDescription }
    var severity: ErrorSeverity { .error }
    var recoveryOptions: [ErrorRecoveryOption] { [.retry, .cancel] }

    var errorDescription: String? { message }
}

/// Storage error wrapper
struct StorageAppError: AppError {
    let storageError: StorageError

    var title: String { "Storage Error" }
    var message: String { storageError.localizedDescription ?? "An unknown storage error occurred" }
    var severity: ErrorSeverity { .error }
    var recoveryOptions: [ErrorRecoveryOption] {
        switch storageError {
        case .notFound:
            return [.cancel]
        default:
            return [.retry, .cancel, .contactSupport]
        }
    }

    var errorDescription: String? { message }
}

/// AI service error wrapper
struct AIAppError: AppError {
    let aiError: AIServiceError

    var title: String {
        switch aiError {
        case .transcriptionFailed: return "Transcription Failed"
        case .summarizationFailed: return "Summarization Failed"
        case .chatFailed: return "Chat Failed"
        default: return "AI Service Error"
        }
    }

    var message: String { aiError.localizedDescription ?? "An unknown AI service error occurred" }
    var severity: ErrorSeverity { .error }
    var recoveryOptions: [ErrorRecoveryOption] { [.retry, .cancel, .contactSupport] }

    var errorDescription: String? { message }
}

/// Network error
struct NetworkAppError: AppError {
    let underlyingError: Error?
    let customMessage: String?

    var title: String { "Network Error" }
    var message: String {
        customMessage ?? underlyingError?.localizedDescription ?? "Please check your internet connection"
    }
    var severity: ErrorSeverity { .warning }
    var recoveryOptions: [ErrorRecoveryOption] { [.retry, .cancel] }

    var errorDescription: String? { message }
}

/// Validation error
struct ValidationError: AppError {
    let field: String
    let reason: String

    var title: String { "Validation Error" }
    var message: String { "\(field): \(reason)" }
    var severity: ErrorSeverity { .warning }
    var recoveryOptions: [ErrorRecoveryOption] { [.cancel] }

    var errorDescription: String? { message }
}

// MARK: - SwiftUI Error View

struct ErrorAlert: ViewModifier {
    @ObservedObject var errorHandler: ErrorHandler

    func body(content: Content) -> some View {
        content
            .alert(
                errorHandler.currentError?.title ?? "Error",
                isPresented: $errorHandler.isShowingError,
                presenting: errorHandler.currentError
            ) { error in
                // Recovery options
                ForEach(error.recoveryOptions, id: \.self) { option in
                    Button(option.title) {
                        handleRecoveryOption(option)
                    }
                }
            } message: { error in
                Text(error.message)
            }
    }

    private func handleRecoveryOption(_ option: ErrorRecoveryOption) {
        switch option {
        case .retry:
            // App-specific retry logic
            errorHandler.dismissError()
        case .cancel:
            errorHandler.dismissError()
        case .contactSupport:
            // Open support email or form
            errorHandler.dismissError()
        case .viewLogs:
            // Navigate to logs view
            errorHandler.dismissError()
        case .goToSettings:
            // Navigate to settings
            errorHandler.dismissError()
        }
    }
}

extension View {
    /// Add global error handling to a view
    func handleErrors() -> some View {
        modifier(ErrorAlert(errorHandler: ErrorHandler.shared))
    }
}

// MARK: - Result Helpers

extension Result {
    /// Handle result with error handler
    @MainActor
    func handle(
        onSuccess: (Success) -> Void,
        onFailure: ((Failure) -> Void)? = nil
    ) where Failure == Error {
        switch self {
        case .success(let value):
            onSuccess(value)
        case .failure(let error):
            ErrorHandler.shared.handle(error)
            onFailure?(error)
        }
    }
}
