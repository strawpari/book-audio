# 🤝 Contributing Guide

Thank you for your interest in contributing to the EPUB Audiobook Converter! This guide will help you get started with development and ensure your contributions align with our project standards.

## 📋 Table of Contents

- [Getting Started](#getting-started)
- [Development Workflow](#development-workflow)
- [Code Style Guidelines](#code-style-guidelines)
- [Testing Requirements](#testing-requirements)
- [Pull Request Process](#pull-request-process)
- [Issue Guidelines](#issue-guidelines)
- [Architecture Guidelines](#architecture-guidelines)

## 🚀 Getting Started

### Prerequisites
- **Xcode 15.0+** with iOS 15+ SDK
- **Swift 5.9+** language support
- **Git** for version control
- **OpenAI API key** (optional, for TTS testing)

### Development Setup

1. **Fork the Repository**
   ```bash
   # Fork on GitHub, then clone your fork
   git clone https://github.com/your-username/book-audio.git
   cd book-audio
   ```

2. **Set Up Development Environment**
   ```bash
   # Open in Xcode
   open book-audio.xcodeproj
   
   # Packages should auto-resolve
   # If not, resolve manually in Xcode
   ```

3. **Create Development Branch**
   ```bash
   git checkout -b feature/your-feature-name
   # or
   git checkout -b bugfix/issue-description
   ```

4. **Verify Setup**
   - Build the project (Cmd+B)
   - Run tests (Cmd+U)
   - Launch in simulator (Cmd+R)

## 🔄 Development Workflow

### Branch Naming Convention
- `feature/feature-name` - New features
- `bugfix/issue-description` - Bug fixes
- `refactor/component-name` - Code refactoring
- `docs/section-name` - Documentation updates
- `test/test-description` - Test improvements

### Commit Message Format
```
type(scope): brief description

Detailed explanation of what and why (if needed)

Closes #issue-number (if applicable)
```

**Types:**
- `feat`: New feature
- `fix`: Bug fix
- `docs`: Documentation
- `style`: Code style changes
- `refactor`: Code refactoring
- `test`: Testing improvements
- `chore`: Maintenance tasks

**Examples:**
```bash
git commit -m "feat(epub): add metadata extraction from OPF files"
git commit -m "fix(tts): handle rate limiting with exponential backoff"
git commit -m "docs(api): update OpenAI setup instructions"
```

### Development Process

1. **Create Issue First** (for significant changes)
2. **Write Tests** (for new functionality)
3. **Implement Feature** (following style guidelines)
4. **Update Documentation** (if needed)
5. **Test Thoroughly** (unit, integration, manual)
6. **Submit Pull Request** (with detailed description)

## 📝 Code Style Guidelines

### Swift Style Guide

#### Naming Conventions
```swift
// Classes, Structs, Enums - PascalCase
class EPUBParser
struct Chapter
enum TTSProvider

// Functions, Variables - camelCase
func parseEPUB(from url: URL)
var isProcessing: Bool

// Constants - camelCase or SCREAMING_SNAKE_CASE for global
let maxFileSize = 100_000_000
static let DEFAULT_TIMEOUT: TimeInterval = 30.0

// Private properties - leading underscore optional
private var _cache: [String: Any] = [:]
```

#### File Organization
```swift
// MARK: - Imports
import Foundation
import SwiftUI

// MARK: - Type Definition
class ServiceName {
    
    // MARK: - Properties
    @Published var property: Type
    private let dependency: Dependency
    
    // MARK: - Initialization
    init(dependency: Dependency) {
        self.dependency = dependency
    }
    
    // MARK: - Public Methods
    func publicMethod() {
        // Implementation
    }
    
    // MARK: - Private Methods
    private func privateMethod() {
        // Implementation
    }
}

// MARK: - Extensions
extension ServiceName: Protocol {
    // Protocol conformance
}
```

#### Documentation Comments
```swift
/// Service responsible for parsing EPUB files
/// 
/// Handles EPUB file extraction, metadata parsing, and chapter content processing
/// using ZIPFoundation for archive operations.
class EPUBParser: ObservableObject {
    
    /// Parses an EPUB file from the given URL
    /// 
    /// - Parameter fileURL: URL pointing to the EPUB file
    /// - Returns: Parsed book metadata and chapters
    /// - Throws: EPUBError if parsing fails
    func parseEPUB(from fileURL: URL) async throws -> ParseResult {
        // Implementation
    }
}
```

#### Error Handling
```swift
// Use typed errors
enum EPUBError: LocalizedError {
    case invalidFile
    case parsingFailed(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidFile:
            return "Invalid EPUB file format"
        case .parsingFailed(let details):
            return "Parsing failed: \(details)"
        }
    }
}

// Use async/await with proper error propagation
func parseContent() async throws -> Content {
    do {
        return try await heavyOperation()
    } catch {
        print("Operation failed: \(error)")
        throw ProcessingError.contentParsing(error)
    }
}
```

### SwiftUI Best Practices

#### View Organization
```swift
struct ContentView: View {
    // MARK: - Properties
    @StateObject private var viewModel = ViewModel()
    @State private var isLoading = false
    
    // MARK: - Body
    var body: some View {
        content
            .navigationTitle("Title")
            .onAppear { viewModel.load() }
    }
    
    // MARK: - View Components
    @ViewBuilder
    private var content: some View {
        if isLoading {
            loadingView
        } else {
            mainContent
        }
    }
    
    private var loadingView: some View {
        ProgressView()
    }
    
    private var mainContent: some View {
        VStack {
            // Content
        }
    }
}
```

#### State Management
```swift
// Use @StateObject for owned objects
@StateObject private var parser = EPUBParser()

// Use @ObservedObject for injected dependencies
@ObservedObject var ttsManager: TTSManager

// Use @State for simple view state
@State private var isExpanded = false

// Use @Environment for shared dependencies
@Environment(\.managedObjectContext) private var viewContext
```

## 🧪 Testing Requirements

### Unit Tests
```swift
// Test file naming: ServiceNameTests.swift
class EPUBParserTests: XCTestCase {
    
    var parser: EPUBParser!
    
    override func setUp() {
        super.setUp()
        parser = EPUBParser()
    }
    
    override func tearDown() {
        parser = nil
        super.tearDown()
    }
    
    func testParseValidEPUB() async throws {
        // Given
        let testURL = Bundle(for: type(of: self)).url(forResource: "test", withExtension: "epub")!
        
        // When
        let result = try await parser.parseEPUB(from: testURL)
        
        // Then
        XCTAssertEqual(result.book.title, "Expected Title")
        XCTAssertFalse(result.chapters.isEmpty)
    }
}
```

### UI Tests
```swift
class BookAudioUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUp() {
        super.setUp()
        app = XCUIApplication()
        app.launch()
    }
    
    func testBookImportFlow() {
        // Test user interface interactions
        app.buttons["Import Book"].tap()
        // ... test steps
    }
}
```

### Testing Guidelines
- **Write tests first** for new functionality (TDD)
- **Test edge cases** and error conditions
- **Mock external dependencies** (API calls, file system)
- **Maintain >80% code coverage** for critical paths
- **Use descriptive test names** that explain the scenario

## 📤 Pull Request Process

### Before Submitting

1. **Ensure Tests Pass**
   ```bash
   # Run all tests
   xcodebuild test -scheme book-audio -destination 'platform=iOS Simulator,name=iPhone 15'
   ```

2. **Check Code Style**
   ```bash
   # Use SwiftLint if configured
   swiftlint
   ```

3. **Update Documentation**
   - Add/update code comments
   - Update README if needed
   - Update API documentation

4. **Test Manually**
   - Build and run in simulator
   - Test affected functionality
   - Verify no regressions

### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Breaking change
- [ ] Documentation update

## Testing
- [ ] Unit tests added/updated
- [ ] Manual testing completed
- [ ] No regressions introduced

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Comments added for complex logic
- [ ] Documentation updated
- [ ] Tests pass locally

## Screenshots (if applicable)
Include screenshots for UI changes

## Additional Notes
Any additional context or considerations
```

### Review Process

1. **Automated Checks** - CI/CD pipeline runs tests
2. **Code Review** - Maintainers review code quality
3. **Manual Testing** - Functional verification
4. **Approval** - At least one maintainer approval required
5. **Merge** - Squash and merge to main branch

## 🐛 Issue Guidelines

### Bug Reports
```markdown
**Bug Description**
Clear description of the problem

**Steps to Reproduce**
1. Step one
2. Step two
3. Step three

**Expected Behavior**
What should happen

**Actual Behavior**
What actually happens

**Environment**
- iOS version:
- Xcode version:
- Device/Simulator:

**Additional Context**
Screenshots, logs, or other relevant information
```

### Feature Requests
```markdown
**Feature Description**
Clear description of the requested feature

**Use Case**
Why is this feature needed?

**Proposed Solution**
How should this feature work?

**Alternative Solutions**
Other approaches considered

**Additional Context**
Mockups, examples, or related features
```

## 🏗️ Architecture Guidelines

### Service Design
- **Single Responsibility** - Each service has one clear purpose
- **Protocol-Based** - Define protocols for testability
- **Async/Await** - Use modern concurrency patterns
- **Error Handling** - Comprehensive error types and handling

### Data Layer
- **Core Data** for persistent storage
- **Value Types** for data transfer
- **Relationships** properly modeled
- **Migration** support for schema changes

### UI Layer
- **SwiftUI** for all new interfaces
- **MVVM** pattern with ObservableObject
- **Environment Objects** for dependency injection
- **Accessibility** support throughout

## 📚 Resources

### Development Resources
- [Swift.org Style Guide](https://swift.org/documentation/api-design-guidelines/)
- [SwiftUI Documentation](https://developer.apple.com/documentation/swiftui)
- [Core Data Programming Guide](https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/CoreData/)

### Project-Specific Docs
- [Architecture Documentation](ARCHITECTURE.md)
- [API Setup Guide](API_SETUP.md)
- [Project README](../README.md)

## 🆘 Getting Help

### Communication Channels
- **GitHub Issues** - Bug reports and feature requests
- **GitHub Discussions** - General questions and ideas
- **Code Review** - Feedback on pull requests

### Maintainer Contact
- Create an issue for project questions
- Tag maintainers for urgent matters
- Follow up on stale PRs after one week

---

Thank you for contributing to the EPUB Audiobook Converter! Your efforts help make digital books more accessible to everyone. 📚🎧
