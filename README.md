# 📚🎧 EPUB Audiobook Converter

A professional iOS application for converting EPUB books into high-quality audiobooks using advanced text-to-speech technology.

## 🎯 Project Overview

The EPUB Audiobook Converter transforms digital books into immersive audio experiences, making literature accessible to users who prefer audio content or have visual impairments.

### Key Features
- 📖 **EPUB Import & Parsing** - Support for standard EPUB 2/3 formats
- 🎙️ **Advanced Text-to-Speech** - OpenAI TTS integration with multiple voice options
- 📱 **Native iOS App** - Built with SwiftUI for iOS 15+
- 💾 **Core Data Storage** - Persistent book library and reading progress
- 🎵 **Audio Management** - Chapter-based playback with position tracking
- 🎨 **Modern UI/UX** - Clean, accessible interface design

## 🏗️ Architecture Overview

### Service Layer
- **EPUBParser** - Handles EPUB file extraction and content parsing using ZIPFoundation
- **TTSManager** - Manages text-to-speech conversion with OpenAI and system TTS fallback
- **CoreDataStack** - Provides robust data persistence and management

### Data Models
- **Book** - Core Data entity with metadata, progress tracking, and file management
- **Chapter** - Structured chapter data with content and audio generation status
- **ReadingPosition** - Precise position tracking for seamless resume functionality

### Views
- **ContentView** - Main app interface with navigation and status display
- **BookListView** - Library interface for book management and selection

### Utilities
- **Constants** - Centralized configuration and app-wide constants
- **Extensions** - Swift extensions for enhanced functionality
- **APIConfiguration** - Secure API key management and service configuration

## 🚀 Getting Started

### Prerequisites
- **Xcode 15.0+** - Latest Xcode with iOS 15+ SDK
- **iOS 15.0+** - Minimum deployment target
- **Swift 5.9+** - Modern Swift language features
- **macOS 13.0+** - For development environment

### Development Setup

1. **Clone Repository**
   ```bash
   git clone [repository-url]
   cd book-audio
   ```

2. **Open in Xcode**
   ```bash
   open book-audio.xcodeproj
   ```

3. **Package Dependencies**
   
   The project uses Swift Package Manager with these dependencies:
   - **ZIPFoundation** (v0.9.0+) - EPUB file extraction
   - **OpenAI Swift SDK** (v0.2.0+) - Advanced TTS capabilities
   
   Packages should auto-resolve in Xcode. If not, manually add:
   - `https://github.com/weichsel/ZIPFoundation.git`
   - `https://github.com/MacPaw/OpenAI.git`

4. **Build & Run**
   - Select iOS Simulator (iPhone 15+ recommended)
   - Press **Cmd+R** to build and run
   - App should launch with setup complete interface

### API Configuration (Optional)

For advanced TTS features, configure OpenAI API:

1. **Get OpenAI API Key** from [OpenAI Platform](https://platform.openai.com)
2. **Add to Keychain** using `APIConfiguration.shared.setOpenAIAPIKey("your-key")`
3. **Restart app** to enable OpenAI TTS voices

See [API_SETUP.md](docs/API_SETUP.md) for detailed configuration.

## 🏛️ Project Structure

```
book-audio/
├── book-audio/                    # Main app target
│   ├── Models/                    # Data models and Core Data
│   │   ├── Book.swift            # Core Data book entity
│   │   ├── Chapter.swift         # Chapter data structure
│   │   ├── ReadingPosition.swift # Position tracking
│   │   └── CoreDataStack.swift   # Core Data management
│   ├── Views/                     # SwiftUI views
│   │   ├── ContentView.swift     # Main app view
│   │   └── BookListView.swift    # Book library interface
│   ├── Services/                  # Business logic layer
│   │   ├── EPUBParser.swift      # EPUB file processing
│   │   └── TTSManager.swift      # Text-to-speech management
│   ├── Utils/                     # Utilities and helpers
│   │   ├── Constants.swift       # App configuration
│   │   ├── Extensions.swift      # Swift extensions
│   │   └── APIConfiguration.swift # API key management
│   ├── Resources/                 # Assets and samples
│   ├── Assets.xcassets/          # App icons and images
│   ├── BookAudioModel.xcdatamodeld/ # Core Data model
│   └── book_audioApp.swift       # App entry point
├── book-audioTests/              # Unit tests
├── book-audioUITests/            # UI tests
├── docs/                         # Documentation
├── Package.swift                 # Package dependencies documentation
└── README.md                     # This file
```

## 🔧 Build Configuration

### Debug Build
- All logging enabled
- Development API endpoints
- Simulator optimized
- Full error reporting

### Release Build
- Optimized performance
- Production API endpoints
- App Store ready
- Minimal logging

## 📋 Development Phases

### ✅ Phase 0: Project Setup (Complete)
- [x] Professional iOS project structure
- [x] Core Data integration
- [x] Swift Package Manager dependencies
- [x] Service layer architecture
- [x] Basic UI framework

### 🚧 Phase 1: EPUB Parser (In Progress)
- [ ] Complete EPUB 2/3 specification support
- [ ] Metadata extraction (title, author, description)
- [ ] Chapter parsing and content extraction
- [ ] HTML content cleaning and processing
- [ ] Cover image extraction

### 📅 Phase 2: Text-to-Speech Engine
- [ ] OpenAI TTS integration
- [ ] Voice selection and customization
- [ ] Audio file generation and management
- [ ] Batch processing capabilities
- [ ] Progress tracking and cancellation

### 📅 Phase 3: Audio Playback
- [ ] AVAudioPlayer integration
- [ ] Chapter navigation controls
- [ ] Position tracking and resume
- [ ] Playback speed control
- [ ] Background audio support

### 📅 Phase 4: Library Management
- [ ] Book import and organization
- [ ] Reading progress tracking
- [ ] Search and filtering
- [ ] Export and sharing
- [ ] Statistics and analytics

### 📅 Phase 5: Polish & Distribution
- [ ] UI/UX refinement
- [ ] Accessibility improvements
- [ ] Performance optimization
- [ ] App Store preparation
- [ ] Documentation completion

## 🧪 Testing

### Unit Tests
```bash
# Run unit tests
Cmd+U in Xcode
```

### UI Tests
```bash
# Run UI tests
Cmd+U with UI test target selected
```

### Manual Testing
- Import sample EPUB files
- Test TTS generation
- Verify audio playback
- Check data persistence

## 📖 Documentation

- **[ARCHITECTURE.md](docs/ARCHITECTURE.md)** - Detailed architecture and design patterns
- **[API_SETUP.md](docs/API_SETUP.md)** - TTS service configuration guide
- **[CONTRIBUTING.md](docs/CONTRIBUTING.md)** - Development guidelines and standards

## 🤝 Contributing

We welcome contributions! Please read [CONTRIBUTING.md](docs/CONTRIBUTING.md) for:
- Code style guidelines
- Development workflow
- Pull request process
- Testing requirements

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🆘 Support

### Common Issues
- **Build Failures**: Clean build folder (Cmd+Shift+K) and rebuild
- **Package Errors**: Reset package caches in Xcode
- **TTS Not Working**: Verify API configuration and network connectivity

### Getting Help
- Check existing [Issues](../../issues)
- Create new issue with detailed description
- Include Xcode version and iOS target

## 🚀 Deployment

### Requirements
- Apple Developer Account (for device testing)
- iOS 15+ deployment target
- Valid code signing certificates

### App Store Submission
See deployment documentation for App Store guidelines and submission process.

---

**Version**: Phase 0 Complete  
**Last Updated**: August 2025  
**Minimum iOS**: 15.0  
**Swift Version**: 5.9+
