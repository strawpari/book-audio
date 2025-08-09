//
//  Constants.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import SwiftUI

/// Application-wide constants and configuration values
/// Centralizes all hardcoded values for easy maintenance and consistency
@available(iOS 15.0, *)
struct Constants {
    
    // MARK: - App Information
    
    struct App {
        static let name = "EPUB Audiobook Converter"
        static let version = "1.0.0"
        static let bundleIdentifier = "com.example.book-audio"
        static let supportEmail = "support@example.com"
        static let privacyPolicyURL = "https://example.com/privacy"
        static let termsOfServiceURL = "https://example.com/terms"
    }
    
    // MARK: - File System
    
    struct FileSystem {
        static let documentsDirectory = "Documents"
        static let audiobooksDirectory = "Audiobooks"
        static let tempDirectory = "Temp"
        static let cacheDirectory = "Cache"
        
        /// Supported file extensions for import
        static let supportedFileExtensions = ["epub"]
        
        /// Maximum file size for import (100 MB)
        static let maxFileSize: Int64 = 100 * 1024 * 1024
        
        /// Audio file extensions we generate
        static let audioFileExtensions = ["m4a", "mp3", "wav"]
        
        /// Default audio file format
        static let defaultAudioFormat = "m4a"
    }
    
    // MARK: - Audio Settings
    
    struct Audio {
        /// Default speech rate (words per minute equivalent)
        static let defaultSpeechRate: Float = 0.5
        
        /// Speech rate range
        static let minSpeechRate: Float = 0.1
        static let maxSpeechRate: Float = 1.0
        
        /// Default pitch multiplier
        static let defaultPitch: Float = 1.0
        
        /// Pitch range
        static let minPitch: Float = 0.5
        static let maxPitch: Float = 2.0
        
        /// Default volume
        static let defaultVolume: Float = 1.0
        
        /// Audio quality settings
        enum Quality: String, CaseIterable {
            case low = "low"
            case standard = "standard"
            case high = "high"
            
            var bitrate: Int {
                switch self {
                case .low: return 64
                case .standard: return 128
                case .high: return 256
                }
            }
            
            var sampleRate: Int {
                switch self {
                case .low: return 22050
                case .standard: return 44100
                case .high: return 48000
                }
            }
        }
        
        static let defaultQuality = Quality.standard
    }
    
    // MARK: - Text Processing
    
    struct TextProcessing {
        /// Average words per minute for reading time estimation
        static let averageReadingSpeed = 200
        
        /// Maximum chapter size for processing (characters)
        static let maxChapterSize = 50000
        
        /// Minimum chapter size to be considered valid
        static let minChapterSize = 100
        
        /// Characters to use for text chunking
        static let chunkDelimiters = [".","!","?","\n"]
        
        /// Maximum chunk size for TTS processing
        static let maxTTSChunkSize = 4000
    }
    
    // MARK: - User Interface
    
    struct UI {
        /// Animation durations
        static let shortAnimationDuration: Double = 0.2
        static let mediumAnimationDuration: Double = 0.4
        static let longAnimationDuration: Double = 0.6
        
        /// Corner radius values
        static let smallCornerRadius: CGFloat = 8
        static let mediumCornerRadius: CGFloat = 12
        static let largeCornerRadius: CGFloat = 16
        
        /// Padding values
        static let smallPadding: CGFloat = 8
        static let mediumPadding: CGFloat = 16
        static let largePadding: CGFloat = 24
        
        /// Icon sizes
        static let smallIconSize: CGFloat = 16
        static let mediumIconSize: CGFloat = 24
        static let largeIconSize: CGFloat = 32
        static let extraLargeIconSize: CGFloat = 48
        
        /// Colors
        struct Colors {
            static let primary = Color.blue
            static let secondary = Color.gray
            static let accent = Color.orange
            static let success = Color.green
            static let warning = Color.yellow
            static let error = Color.red
            static let background = Color(.systemBackground)
            static let secondaryBackground = Color(.secondarySystemBackground)
        }
        
        /// Fonts
        struct Fonts {
            static let title = Font.largeTitle
            static let heading = Font.title2
            static let body = Font.body
            static let caption = Font.caption
            static let monospace = Font.system(.body, design: .monospaced)
        }
    }
    
    // MARK: - Core Data
    
    struct CoreData {
        static let modelName = "BookAudioModel"
        static let storeType = "sqlite"
        static let storeFileName = "BookAudio.sqlite"
        
        /// Entity names
        struct Entities {
            static let book = "Book"
            static let readingSession = "ReadingSession"
        }
        
        /// Batch sizes for fetch requests
        static let defaultFetchBatchSize = 20
        static let largeFetchBatchSize = 100
    }
    
    // MARK: - Networking
    
    struct Network {
        /// Request timeout intervals
        static let defaultTimeout: TimeInterval = 30.0
        static let uploadTimeout: TimeInterval = 120.0
        static let downloadTimeout: TimeInterval = 300.0
        
        /// Retry configuration
        static let maxRetryAttempts = 3
        static let retryDelay: TimeInterval = 1.0
    }
    
    // MARK: - User Defaults Keys
    
    struct UserDefaultsKeys {
        static let selectedVoiceID = "selectedVoiceID"
        static let speechRate = "speechRate"
        static let speechPitch = "speechPitch"
        static let speechVolume = "speechVolume"
        static let audioQuality = "audioQuality"
        static let hasCompletedOnboarding = "hasCompletedOnboarding"
        static let lastAppVersion = "lastAppVersion"
        static let isFirstLaunch = "isFirstLaunch"
        static let preferredLanguage = "preferredLanguage"
        static let autoPlayNextChapter = "autoPlayNextChapter"
        static let saveReadingPosition = "saveReadingPosition"
    }
    
    // MARK: - Accessibility
    
    struct Accessibility {
        /// Voice Over labels
        struct VoiceOver {
            static let playButton = "Play audiobook"
            static let pauseButton = "Pause audiobook"
            static let nextChapterButton = "Next chapter"
            static let previousChapterButton = "Previous chapter"
            static let progressSlider = "Playback progress"
            static let volumeSlider = "Volume control"
            static let speedSlider = "Playback speed"
        }
        
        /// Dynamic type support
        static let supportsLargeText = true
        static let maximumContentSizeCategory = UIContentSizeCategory.accessibilityExtraExtraExtraLarge
    }
    
    // MARK: - Validation
    
    struct Validation {
        /// Book title constraints
        static let minBookTitleLength = 1
        static let maxBookTitleLength = 200
        
        /// Author name constraints
        static let maxAuthorNameLength = 100
        
        /// File name constraints
        static let maxFileNameLength = 255
        
        /// Text content constraints
        static let minTextLength = 10
        static let maxTextLength = 1_000_000 // 1 million characters
    }
    
    // MARK: - Performance
    
    struct Performance {
        /// Background processing limits
        static let maxConcurrentOperations = 3
        static let backgroundTaskTimeout: TimeInterval = 30.0
        
        /// Memory usage thresholds
        static let memoryWarningThreshold = 0.8 // 80% of available memory
        static let maxCacheSize: Int64 = 50 * 1024 * 1024 // 50 MB
        
        /// Processing chunk sizes
        static let textProcessingChunkSize = 1000
        static let audioProcessingChunkSize = 10 * 1024 * 1024 // 10 MB
    }
    
    // MARK: - Debug
    
    struct Debug {
        #if DEBUG
        static let isDebugMode = true
        static let enableVerboseLogging = true
        static let enablePerformanceMetrics = true
        #else
        static let isDebugMode = false
        static let enableVerboseLogging = false
        static let enablePerformanceMetrics = false
        #endif
        
        /// Log categories
        enum LogCategory: String {
            case general = "General"
            case coreData = "CoreData"
            case tts = "TextToSpeech"
            case epub = "EPUBParser"
            case audio = "Audio"
            case ui = "UserInterface"
            case network = "Network"
        }
    }
}

// MARK: - Environment Values

extension Constants {
    
    /// Environment-specific configuration
    struct Environment {
        
        #if DEBUG
        static let current = "development"
        static let baseURL = "https://dev-api.example.com"
        static let enableAnalytics = false
        #elseif TESTFLIGHT
        static let current = "staging"
        static let baseURL = "https://staging-api.example.com"
        static let enableAnalytics = true
        #else
        static let current = "production"
        static let baseURL = "https://api.example.com"
        static let enableAnalytics = true
        #endif
        
        static let isDevelopment = current == "development"
        static let isStaging = current == "staging"
        static let isProduction = current == "production"
    }
}

// MARK: - Feature Flags

extension Constants {
    
    /// Feature flags for enabling/disabling functionality
    struct FeatureFlags {
        static let enableCloudSync = false
        static let enableVoiceCloning = false
        static let enableBatchProcessing = true
        static let enableAdvancedAudioSettings = true
        static let enableReadingStats = true
        static let enableSocialSharing = false
        static let enableInAppPurchases = false
        static let enablePushNotifications = false
    }
}
