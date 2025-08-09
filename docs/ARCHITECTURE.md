# 🏗️ Architecture Documentation

## Overview

The EPUB Audiobook Converter follows a clean architecture pattern with clear separation of concerns, designed for maintainability, testability, and scalability.

## 🎯 Architectural Principles

### 1. Service-Oriented Architecture
- **Services** handle business logic and external integrations
- **Models** represent data structures and Core Data entities
- **Views** manage UI presentation and user interaction
- **Utils** provide shared functionality and configuration

### 2. Dependency Injection
- Services are injected through SwiftUI environment objects
- Core Data contexts passed through environment
- Configuration managed through singletons with clear interfaces

### 3. Async/Await Throughout
- All I/O operations use modern async/await patterns
- Progress tracking with @Published properties
- Clean error handling with typed error enums

## 📦 Layer Breakdown

### Models Layer (`Models/`)

#### Core Data Entities
```swift
Book (NSManagedObject)
├── id: UUID
├── title: String
├── author: String?
├── filePath: String
├── currentPosition: Int32
├── totalChapters: Int32
├── isCompleted: Bool
├── createdAt: Date
└── updatedAt: Date
```

#### Value Types
```swift
Chapter (Struct)
├── id: UUID
├── title: String
├── content: String
├── chapterNumber: Int
├── wordCount: Int
└── estimatedDuration: TimeInterval

ReadingPosition (Struct)
├── bookId: UUID
├── chapterId: UUID
├── chapterNumber: Int
├── timeOffset: TimeInterval
└── timestamp: Date
```

#### Data Management
```swift
CoreDataStack
├── Singleton pattern for app-wide access
├── Main context for UI operations
├── Background contexts for heavy operations
├── Automatic change merging
└── Error handling and recovery
```

### Services Layer (`Services/`)

#### EPUBParser Service
```swift
EPUBParser: ObservableObject
├── Dependencies: ZIPFoundation
├── Responsibilities:
│   ├── EPUB file validation
│   ├── ZIP archive extraction
│   ├── Metadata parsing (container.xml, OPF)
│   ├── Chapter content extraction
│   └── HTML content cleaning
├── Progress tracking via @Published properties
└── Async/await throughout
```

**Key Methods:**
- `parseEPUB(from: URL) async throws -> ParseResult`
- `extractMetadata(from: Archive) async throws -> BookMetadata`
- `extractChapters(from: Archive) async throws -> [Chapter]`

#### TTSManager Service
```swift
TTSManager: TTSManagerProtocol, ObservableObject
├── Dependencies: OpenAI, AVFoundation
├── Responsibilities:
│   ├── Voice management and selection
│   ├── OpenAI TTS integration
│   ├── System TTS fallback
│   ├── Audio file generation
│   └── Progress tracking
├── Hybrid approach: OpenAI + System TTS
└── Secure API key management
```

**Key Methods:**
- `generateAudio(for: Chapter, outputURL: URL) async throws`
- `generateWithOpenAI(chapter:outputURL:client:) async throws`
- `generateWithSystemTTS(chapter:outputURL:) async throws`

### Views Layer (`Views/`)

#### SwiftUI Architecture
```swift
ContentView: View
├── Main navigation and app status
├── Environment objects injection
├── Navigation structure ready for expansion
└── Professional placeholder UI

BookListView: View
├── Core Data integration with @FetchRequest
├── Book library management
├── CRUD operations for books
└── SwiftUI List with navigation
```

**Design Patterns:**
- **MVVM**: Views observe @ObservableObject services
- **Environment Objects**: Dependency injection via SwiftUI
- **@FetchRequest**: Direct Core Data integration
- **Navigation**: Programmatic navigation ready for expansion

### Utils Layer (`Utils/`)

#### Configuration Management
```swift
Constants
├── App-wide configuration
├── File system paths and limits
├── Audio quality settings
├── UI constants and styling
└── Feature flags and environment settings

APIConfiguration
├── Secure Keychain storage for API keys
├── Environment-specific configuration
├── TTS provider selection
└── Validation and error handling
```

#### Swift Extensions
```swift
Extensions
├── String processing and validation
├── Date formatting and calculations
├── File system helpers
├── SwiftUI view modifiers
└── Collection utilities
```

## 🔄 Data Flow

### EPUB Import Flow
```
User Selects EPUB
    ↓
EPUBParser.parseEPUB()
    ↓
ZIPFoundation extracts archive
    ↓
Parse metadata and chapters
    ↓
Create Book entity in Core Data
    ↓
Update UI via @FetchRequest
```

### TTS Generation Flow
```
User Requests Audio Generation
    ↓
TTSManager.generateAudio()
    ↓
Check OpenAI availability
    ↓
Generate audio (OpenAI or System)
    ↓
Save audio file to disk
    ↓
Update Chapter with audio path
    ↓
UI reflects completion status
```

### Core Data Integration
```
UI Changes (SwiftUI)
    ↓
Core Data Context (Main)
    ↓
Automatic change notification
    ↓
@FetchRequest updates UI
    ↓
Background sync if needed
```

## 🧪 Testing Architecture

### Unit Testing Strategy
- **Service Layer**: Mock dependencies, test business logic
- **Model Layer**: Test Core Data operations and validations
- **Utils Layer**: Test extensions and helper functions

### UI Testing Strategy
- **Integration Tests**: Full user flow testing
- **View Tests**: SwiftUI component testing
- **Navigation Tests**: Screen-to-screen flow validation

## 🔒 Security Architecture

### API Key Management
```swift
APIConfiguration
├── Keychain storage for sensitive data
├── No hardcoded API keys
├── Environment-specific configuration
└── Secure retrieval and validation
```

### File System Security
- Sandboxed file access
- Secure temporary file handling
- Audio file encryption (future consideration)

## 🚀 Performance Considerations

### Memory Management
- **Lazy loading** for large EPUB files
- **Background processing** for heavy operations
- **Automatic memory cleanup** in Core Data

### Async Operations
- **Structured concurrency** with async/await
- **Progress tracking** for long-running operations
- **Cancellation support** for user-initiated stops

### Core Data Optimization
- **Batch operations** for large datasets
- **Fault management** for memory efficiency
- **Background context** for non-UI operations

## 🔄 Extensibility Patterns

### Service Abstraction
All services implement protocols, enabling:
- Easy testing with mock implementations
- Service swapping without UI changes
- Plugin architecture for future extensions

### Configuration-Driven Features
- Feature flags for beta functionality
- Environment-specific behavior
- A/B testing support framework

### Modular Design
Each component has:
- Single responsibility
- Clear interfaces
- Minimal coupling
- Maximum cohesion

## 📈 Scalability Considerations

### Multi-Threading
- Main thread for UI operations only
- Background threads for file I/O and processing
- Actor patterns for shared state management

### Storage Scaling
- Core Data with SQLite backend
- Efficient relationship modeling
- Batch processing for large operations

### Network Resilience
- Retry mechanisms for API calls
- Offline functionality where possible
- Graceful degradation for service outages

## 🔮 Future Architecture Evolution

### Planned Enhancements
1. **Plugin Architecture** - Third-party TTS provider support
2. **Cloud Sync** - Cross-device book library synchronization
3. **Streaming Architecture** - Real-time audio generation
4. **AI Integration** - Advanced content analysis and optimization

### Migration Strategy
- Service-oriented design enables gradual migration
- Protocol-based interfaces allow implementation swapping
- Configuration-driven features enable staged rollouts

---

This architecture provides a solid foundation for the EPUB Audiobook Converter while maintaining flexibility for future enhancements and scaling requirements.
