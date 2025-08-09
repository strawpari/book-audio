# 🔑 API Setup Guide

## Overview

The EPUB Audiobook Converter supports multiple text-to-speech providers to deliver high-quality audio generation. This guide covers configuration for all supported TTS services.

## 🤖 OpenAI Text-to-Speech

### Getting Started

1. **Create OpenAI Account**
   - Visit [OpenAI Platform](https://platform.openai.com)
   - Sign up or log in to your account
   - Navigate to API Keys section

2. **Generate API Key**
   - Click "Create new secret key"
   - Name it "EPUB Audiobook Converter"
   - Copy the key immediately (you won't see it again)
   - Store securely - never commit to version control

3. **Check Usage Limits**
   - Review your account's [usage limits](https://platform.openai.com/account/usage)
   - TTS API pricing: ~$15 per 1M characters
   - Set up billing alerts if needed

### Configuration in App

#### Option 1: Programmatic Setup (Development)
```swift
// In your development setup or app delegate
APIConfiguration.shared.setOpenAIAPIKey("sk-your-api-key-here")
```

#### Option 2: Runtime Configuration (Recommended)
```swift
// Add a settings screen in your app to allow users to enter their API key
let apiKey = "sk-..." // From user input
if APIConfiguration.shared.setOpenAIAPIKey(apiKey) {
    print("✅ OpenAI API key configured successfully")
} else {
    print("❌ Failed to save API key")
}
```

#### Option 3: Environment Variables (Development)
```bash
# Add to your development environment
export OPENAI_API_KEY="sk-your-api-key-here"
```

Then in your app:
```swift
if let apiKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] {
    APIConfiguration.shared.setOpenAIAPIKey(apiKey)
}
```

### Available Models and Voices

#### TTS Models
- **tts-1**: Standard quality, faster generation
- **tts-1-hd**: High definition, better quality, slower

#### Voice Options
- **alloy**: Neutral, balanced
- **echo**: Male, clear
- **fable**: British accent, warm
- **onyx**: Deep, authoritative
- **nova**: Young, energetic
- **shimmer**: Soft, gentle

### Usage Example
```swift
// Configure TTS settings
APIConfiguration.shared.openAIModel = "tts-1-hd"
APIConfiguration.shared.openAIVoice = "alloy"

// Generate audio
let ttsManager = TTSManager()
try await ttsManager.generateAudio(for: chapter, outputURL: outputURL)
```

### Rate Limits and Best Practices

#### Rate Limits (as of 2024)
- **Requests per minute**: 3,000
- **Tokens per minute**: 150,000
- **Characters per request**: 4,096 max

#### Best Practices
```swift
// Chunk long content for better processing
extension String {
    func chunkedForTTS(maxLength: Int = 4000) -> [String] {
        // Implementation in Extensions.swift
        return self.chunked(maxLength: maxLength)
    }
}

// Implement retry logic with exponential backoff
func generateWithRetry(chapter: Chapter) async throws {
    var retryCount = 0
    let maxRetries = 3
    
    while retryCount < maxRetries {
        do {
            return try await ttsManager.generateAudio(for: chapter, outputURL: outputURL)
        } catch {
            retryCount += 1
            if retryCount == maxRetries { throw error }
            
            let delay = pow(2.0, Double(retryCount)) // Exponential backoff
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
    }
}
```

## 🎵 System Text-to-Speech (Fallback)

### Configuration

System TTS works out of the box with no additional setup required. It serves as a reliable fallback when OpenAI is unavailable.

#### Available System Voices
```swift
let systemVoices = AVSpeechSynthesisVoice.speechVoices()
for voice in systemVoices {
    print("Voice: \(voice.name), Language: \(voice.language)")
}
```

#### Customization
```swift
// Configure speech parameters
utterance.rate = AVSpeechUtteranceDefaultSpeechRate
utterance.pitchMultiplier = 1.0 // 0.5 to 2.0
utterance.volume = 1.0 // 0.0 to 1.0
```

## 🔧 Service Provider Selection

### Automatic Selection (Recommended)
```swift
// Set TTS provider preference
APIConfiguration.shared.ttsProvider = .hybrid // Default

// Providers available:
// .system - System TTS only
// .openAI - OpenAI TTS only  
// .hybrid - OpenAI with system fallback
```

### Manual Provider Selection
```swift
// Check available providers
let config = APIConfiguration.shared

if config.isOpenAIConfigured() {
    print("✅ OpenAI TTS available")
} else {
    print("⚠️ OpenAI TTS not configured")
}

// Always available
print("✅ System TTS available")
```

## 🔒 Security Best Practices

### API Key Storage
✅ **DO:**
- Store API keys in iOS Keychain
- Use `APIConfiguration` class for secure storage
- Implement key rotation procedures
- Set up monitoring for unusual API usage

❌ **DON'T:**
- Hardcode API keys in source code
- Store keys in UserDefaults or plist files
- Commit keys to version control
- Share keys in logs or error messages

### Example Secure Implementation
```swift
class SecureAPIManager {
    private let keychain = APIConfiguration.shared
    
    func configureOpenAI() -> Bool {
        guard let apiKey = keychain.getOpenAIAPIKey() else {
            // Prompt user for API key
            return false
        }
        
        // Validate key format
        guard apiKey.hasPrefix("sk-") && apiKey.count > 20 else {
            print("❌ Invalid API key format")
            return false
        }
        
        // Test API connectivity
        return testAPIConnection(apiKey: apiKey)
    }
    
    private func testAPIConnection(apiKey: String) -> Bool {
        // Implement basic API test
        return true
    }
}
```

## 🛠 Development Setup

### Environment Configuration

Create a `.env.template` file:
```bash
# Copy this to .env and fill in your values
# Never commit .env to version control

# OpenAI Configuration
OPENAI_API_KEY=sk-your-key-here
OPENAI_MODEL=tts-1-hd
OPENAI_VOICE=alloy

# Development Settings
DEBUG_TTS=true
LOG_LEVEL=debug
```

### Xcode Scheme Configuration

1. **Edit Scheme** → **Run** → **Environment Variables**
2. Add environment variables from your `.env` file
3. Use conditional compilation for debug settings:

```swift
#if DEBUG
// Load development configuration
if let apiKey = ProcessInfo.processInfo.environment["OPENAI_API_KEY"] {
    APIConfiguration.shared.setDevelopmentAPIKey(apiKey)
}
#endif
```

## 📊 Monitoring and Analytics

### Usage Tracking
```swift
// Track API usage for monitoring
struct TTSUsageMetrics {
    let charactersProcessed: Int
    let timeElapsed: TimeInterval
    let provider: TTSProvider
    let success: Bool
}

// Log usage after each generation
func logTTSUsage(metrics: TTSUsageMetrics) {
    #if DEBUG
    print("TTS Usage: \(metrics.charactersProcessed) chars in \(metrics.timeElapsed)s")
    #endif
    
    // Send to analytics service in production
}
```

### Error Monitoring
```swift
enum TTSError: Error, CustomStringConvertible {
    case apiKeyMissing
    case rateLimitExceeded
    case networkError(Error)
    case invalidResponse
    
    var description: String {
        switch self {
        case .apiKeyMissing:
            return "OpenAI API key not configured"
        case .rateLimitExceeded:
            return "API rate limit exceeded"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid API response"
        }
    }
}
```

## 🚨 Troubleshooting

### Common Issues

#### "API Key Not Working"
1. Verify key format starts with `sk-`
2. Check OpenAI account billing status
3. Ensure key has TTS permissions
4. Test with a simple API call

#### "Rate Limit Exceeded"
1. Implement exponential backoff
2. Check current usage in OpenAI dashboard
3. Consider upgrading API tier
4. Use chunking for large content

#### "Audio Generation Fails"
1. Check network connectivity
2. Verify input text length (< 4096 chars)
3. Test with system TTS fallback
4. Check file permissions for output directory

### Debug Mode
```swift
#if DEBUG
extension TTSManager {
    func enableDebugMode() {
        // Log all API requests and responses
        // Track processing times
        // Validate input/output
    }
}
#endif
```

### Support Resources
- [OpenAI API Documentation](https://platform.openai.com/docs/api-reference/audio)
- [OpenAI Support](https://help.openai.com/)
- [iOS TTS Documentation](https://developer.apple.com/documentation/avfoundation/avspeechsynthesizer)

---

**Note**: API keys and usage patterns may change. Always refer to the latest provider documentation for current information.
