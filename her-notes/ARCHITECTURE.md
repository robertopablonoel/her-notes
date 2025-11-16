# Architecture Guide

## 🏗️ Extensibility Improvements

This document outlines the architectural patterns used to ensure the codebase remains flexible and maintainable.

## 1. Protocol-Based Architecture

### Why?
- **Swap implementations** without changing ViewModels
- **Easy testing** with mock services
- **Clear contracts** between components

### Example Usage:

```swift
// ❌ Before: Tightly coupled to Firebase
class ChatViewModel {
    private let firebaseService = FirebaseService.shared
}

// ✅ After: Protocol-based, testable
class ChatViewModel {
    private let aiService: AIServiceProtocol

    init(aiService: AIServiceProtocol = DependencyContainer.shared.aiService) {
        self.aiService = aiService
    }
}
```

## 2. Dependency Injection

### Benefits:
- **Testability**: Inject mocks for unit tests
- **Flexibility**: Swap implementations at runtime
- **Clear dependencies**: Explicit in initializers

### Usage:

```swift
// In production
let viewModel = ChatViewModel()

// In tests
let mockAI = MockAIService()
let viewModel = ChatViewModel(aiService: mockAI)
```

## 3. Feature Flags

### Use Cases:
- **A/B testing** new features
- **Gradual rollouts** to users
- **Kill switches** for problematic features
- **Beta features** for internal testing

### Example:

```swift
// In SwiftUI
FeatureGate(.speakerDiarization) {
    SpeakerDiarizationView()
}

// In code
if FeatureFlagService.shared.isEnabled(.chatEnabled) {
    // Show chat feature
}
```

## 4. Environment Configuration

### Benefits:
- **Safe testing** without affecting production
- **Different configs** per environment
- **Easy deployment** to staging

### Usage:

```swift
let config = EnvironmentConfig.current

// Automatically uses correct Firebase project
let projectId = config.firebaseProjectId

// Environment-specific behavior
if config.environment.isDevelopment {
    // Enable debug features
}
```

## 5. Logging System

### Benefits:
- **Centralized logging** across the app
- **Production/dev different levels**
- **Easy crash reporting integration**

### Usage:

```swift
logger.info("Processing started")
logger.warning("Rate limit approaching")
logger.error("Failed to process: \(error)")
```

## 6. Repository Pattern

### Benefits:
- **Caching**: In-memory cache for faster data access
- **Offline support**: Easy to add sync logic
- **Business logic separation**: Keep data access concerns separate

### Usage:

```swift
// Use repository instead of direct storage access
class HomeViewModel: BaseViewModel {
    private var repository: MinuteRepositoryProtocol {
        dependencies.minuteRepository
    }

    func loadMinutes() async {
        do {
            minutes = try await repository.getAll() // Uses cache if fresh
        } catch {
            ErrorHandler.shared.handle(error)
        }
    }
}
```

## 7. Error Handling

### Typed Errors:

```swift
// Service-specific errors
throw AIServiceError.transcriptionFailed(reason: "...")
throw StorageError.notFound(id: "...")

// Consistent error handling
do {
    let result = try await service.transcribe(url)
} catch let error as AIServiceError {
    // Handle AI-specific error
} catch {
    // Handle generic error
}
```

### Centralized Error Handler:

```swift
// Automatic logging and user presentation
ErrorHandler.shared.handle(error)

// Add error handling to view
MyView()
    .handleErrors()

// Custom app errors with recovery options
struct CustomError: AppError {
    var title: String { "Custom Error" }
    var message: String { "Something went wrong" }
    var severity: ErrorSeverity { .error }
    var recoveryOptions: [ErrorRecoveryOption] { [.retry, .cancel] }
}
```

## Migration Guide

### Step 1: Update ViewModels

```swift
// Old
class HomeViewModel {
    private let storageService = StorageService.shared
}

// New
class HomeViewModel: BaseViewModel {
    private var repository: MinuteRepositoryProtocol {
        dependencies.minuteRepository
    }
}
```

### Step 2: Replace Direct Storage with Repository

```swift
// Old
let minutes = try storageService.fetchAllMinutes()

// New
let minutes = try await repository.getAll() // Benefits from caching
```

### Step 3: Use Logger

```swift
// Replace print() with logger
logger.info("Loaded \(minutes.count) minutes")
logger.error("Failed to save: \(error)")
```

### Step 4: Add Error Handling

```swift
// Old
catch {
    print("Error: \(error)")
}

// New
catch {
    ErrorHandler.shared.handle(error) // Logs + shows to user if needed
}
```

### Step 5: Add Feature Flags

```swift
// Wrap new/experimental features
FeatureGate(.newFeature) {
    NewFeatureView()
}
```

## Testing Strategy

### Unit Tests with Mocks:

```swift
class MockAIService: AIServiceProtocol {
    var transcribeResult: Transcript?
    var shouldFail = false

    func transcribe(audioURL: URL, language: String?) async throws -> Transcript {
        if shouldFail {
            throw AIServiceError.transcriptionFailed(reason: "Mock error")
        }
        return transcribeResult ?? mockTranscript
    }
}

func testChatViewModel() {
    let mock = MockAIService()
    let vm = ChatViewModel(aiService: mock)
    // Test with predictable mock data
}
```

## Future Enhancements

1. **Remote Config**: Feature flags from Firebase Remote Config ⏳ (infrastructure in place)
2. **Analytics Abstraction**: Protocol for analytics (Firebase, Mixpanel, etc.)
3. **Offline Support**: Repository pattern with local cache ✅ (implemented with caching)
4. **API Versioning**: Handle breaking API changes gracefully
5. **Modularization**: Split into Swift frameworks/packages
6. **Crash Reporting**: Integrate Crashlytics or Sentry (hooks in ErrorHandler)
7. **Performance Monitoring**: Track slow operations and bottlenecks
8. **Advanced Caching**: Add cache invalidation strategies and persistence

## Key Principles

1. ✅ **Depend on abstractions** (protocols), not concretions
2. ✅ **Inject dependencies**, don't create them
3. ✅ **Use repositories** for data access (caching, business logic)
4. ✅ **Feature flags** for risky changes
5. ✅ **Log everything** important
6. ✅ **Handle errors** explicitly with typed errors and recovery
7. ✅ **Test** with mocks and protocols
8. ✅ **Environment-aware** configuration
9. ✅ **Centralized error handling** with user-friendly messages
