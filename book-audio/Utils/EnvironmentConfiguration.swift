//
//  EnvironmentConfiguration.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation

/// Manages environment-specific configuration and feature flags
/// Supports development, staging, and production environments
@available(iOS 15.0, *)
class EnvironmentConfiguration {
    
    // MARK: - Singleton
    
    static let shared = EnvironmentConfiguration()
    
    // MARK: - Environment Detection
    
    enum Environment: String, CaseIterable {
        case development = "development"
        case staging = "staging"
        case production = "production"
        
        var displayName: String {
            switch self {
            case .development:
                return "Development"
            case .staging:
                return "Staging"
            case .production:
                return "Production"
            }
        }
    }
    
    // MARK: - Current Environment
    
    var currentEnvironment: Environment {
        #if DEBUG
        return .development
        #elseif STAGING
        return .staging
        #else
        return .production
        #endif
    }
    
    // MARK: - Environment Properties
    
    var isDevelopment: Bool {
        return currentEnvironment == .development
    }
    
    var isStaging: Bool {
        return currentEnvironment == .staging
    }
    
    var isProduction: Bool {
        return currentEnvironment == .production
    }
    
    // MARK: - Configuration Values
    
    /// Debug logging enabled
    var debugLoggingEnabled: Bool {
        return getBool(for: "DEBUG_TTS") ?? isDevelopment
    }
    
    /// Log level
    var logLevel: LogLevel {
        let level = getString(for: "LOG_LEVEL") ?? "info"
        return LogLevel(rawValue: level) ?? .info
    }
    
    /// Mock API responses for development
    var mockAPIResponses: Bool {
        return getBool(for: "MOCK_API_RESPONSES") ?? false
    }
    
    /// Maximum concurrent TTS operations
    var maxConcurrentTTS: Int {
        return getInt(for: "MAX_CONCURRENT_TTS") ?? 3
    }
    
    /// Request timeout in seconds
    var requestTimeout: TimeInterval {
        return getDouble(for: "REQUEST_TIMEOUT") ?? 30.0
    }
    
    /// Maximum retry attempts
    var maxRetryAttempts: Int {
        return getInt(for: "MAX_RETRY_ATTEMPTS") ?? 3
    }
    
    /// Maximum EPUB file size in bytes
    var maxEPUBSize: Int64 {
        let sizeMB = getInt(for: "MAX_EPUB_SIZE") ?? 100
        return Int64(sizeMB) * 1024 * 1024
    }
    
    /// Default audio quality
    var defaultAudioQuality: String {
        return getString(for: "DEFAULT_AUDIO_QUALITY") ?? "standard"
    }
    
    /// Audio output format
    var audioOutputFormat: String {
        return getString(for: "AUDIO_OUTPUT_FORMAT") ?? "m4a"
    }
    
    /// Enable experimental features
    var experimentalFeaturesEnabled: Bool {
        return getBool(for: "ENABLE_EXPERIMENTAL_FEATURES") ?? false
    }
    
    /// Enable analytics
    var analyticsEnabled: Bool {
        return getBool(for: "ENABLE_ANALYTICS") ?? !isDevelopment
    }
    
    /// Use test data in development
    var useTestData: Bool {
        return getBool(for: "USE_TEST_DATA") ?? isDevelopment
    }
    
    /// Cleanup files on app exit
    var cleanupOnExit: Bool {
        return getBool(for: "CLEANUP_ON_EXIT") ?? true
    }
    
    // MARK: - API Configuration
    
    /// Base API URL for current environment
    var apiBaseURL: String {
        switch currentEnvironment {
        case .development:
            return getString(for: "DEV_API_BASE_URL") ?? "https://api.dev.example.com"
        case .staging:
            return "https://api.staging.example.com"
        case .production:
            return getString(for: "PROD_API_BASE_URL") ?? "https://api.example.com"
        }
    }
    
    // MARK: - Initialization
    
    private init() {
        if isDevelopment {
            loadEnvironmentFile()
        }
        logCurrentConfiguration()
    }
    
    // MARK: - Environment File Loading
    
    private func loadEnvironmentFile() {
        guard let envPath = Bundle.main.path(forResource: ".env", ofType: nil),
              let envContent = try? String(contentsOfFile: envPath) else {
            print("⚠️ No .env file found - using default configuration")
            return
        }
        
        parseEnvironmentContent(envContent)
    }
    
    private func parseEnvironmentContent(_ content: String) {
        let lines = content.components(separatedBy: .newlines)
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip comments and empty lines
            guard !trimmed.isEmpty,
                  !trimmed.hasPrefix("#"),
                  trimmed.contains("=") else {
                continue
            }
            
            let components = trimmed.components(separatedBy: "=")
            guard components.count >= 2 else { continue }
            
            let key = components[0].trimmingCharacters(in: .whitespacesAndNewlines)
            let value = components.dropFirst().joined(separator: "=")
                .trimmingCharacters(in: .whitespacesAndNewlines)
            
            setEnvironmentValue(value, forKey: key)
        }
    }
    
    private func setEnvironmentValue(_ value: String, forKey key: String) {
        // Store in process environment for access
        setenv(key, value, 1)
    }
    
    // MARK: - Value Retrieval
    
    private func getString(for key: String) -> String? {
        // Check process environment first (for Xcode scheme variables)
        if let value = ProcessInfo.processInfo.environment[key] {
            return value
        }
        
        // Check if set by environment file
        return getenv(key).map { String(cString: $0) }
    }
    
    private func getBool(for key: String) -> Bool? {
        guard let stringValue = getString(for: key) else { return nil }
        return stringValue.lowercased() == "true"
    }
    
    private func getInt(for key: String) -> Int? {
        guard let stringValue = getString(for: key) else { return nil }
        return Int(stringValue)
    }
    
    private func getDouble(for key: String) -> Double? {
        guard let stringValue = getString(for: key) else { return nil }
        return Double(stringValue)
    }
    
    // MARK: - Logging
    
    enum LogLevel: String, CaseIterable {
        case debug = "debug"
        case info = "info"
        case warning = "warning"
        case error = "error"
        
        var priority: Int {
            switch self {
            case .debug: return 0
            case .info: return 1
            case .warning: return 2
            case .error: return 3
            }
        }
    }
    
    private func logCurrentConfiguration() {
        guard debugLoggingEnabled else { return }
        
        print("""
        📋 Environment Configuration:
        Environment: \(currentEnvironment.displayName)
        Debug Logging: \(debugLoggingEnabled)
        Log Level: \(logLevel.rawValue)
        Mock APIs: \(mockAPIResponses)
        Max Concurrent TTS: \(maxConcurrentTTS)
        Request Timeout: \(requestTimeout)s
        Max EPUB Size: \(maxEPUBSize / 1024 / 1024)MB
        Audio Quality: \(defaultAudioQuality)
        Audio Format: \(audioOutputFormat)
        Experimental Features: \(experimentalFeaturesEnabled)
        Analytics: \(analyticsEnabled)
        Test Data: \(useTestData)
        API Base URL: \(apiBaseURL)
        """)
    }
    
    // MARK: - Runtime Configuration
    
    /// Updates configuration value at runtime (development only)
    func setConfigurationValue(_ value: Any, forKey key: String) {
        guard isDevelopment else {
            print("⚠️ Runtime configuration changes only allowed in development")
            return
        }
        
        let stringValue = String(describing: value)
        setEnvironmentValue(stringValue, forKey: key)
        
        if debugLoggingEnabled {
            print("🔧 Updated configuration: \(key) = \(stringValue)")
        }
    }
    
    /// Resets configuration to defaults (development only)
    func resetToDefaults() {
        guard isDevelopment else { return }
        
        // Clear environment variables
        let keys = [
            "DEBUG_TTS", "LOG_LEVEL", "MOCK_API_RESPONSES",
            "MAX_CONCURRENT_TTS", "REQUEST_TIMEOUT", "MAX_RETRY_ATTEMPTS"
        ]
        
        for key in keys {
            unsetenv(key)
        }
        
        print("🔄 Configuration reset to defaults")
    }
    
    // MARK: - Feature Flags
    
    /// Checks if a feature is enabled
    func isFeatureEnabled(_ feature: String) -> Bool {
        let key = "FEATURE_\(feature.uppercased())"
        return getBool(for: key) ?? false
    }
    
    /// Enables a feature flag (development only)
    func enableFeature(_ feature: String) {
        guard isDevelopment else { return }
        let key = "FEATURE_\(feature.uppercased())"
        setConfigurationValue(true, forKey: key)
    }
    
    /// Disables a feature flag (development only)
    func disableFeature(_ feature: String) {
        guard isDevelopment else { return }
        let key = "FEATURE_\(feature.uppercased())"
        setConfigurationValue(false, forKey: key)
    }
}

// MARK: - Debug Helpers

#if DEBUG
extension EnvironmentConfiguration {
    
    /// Prints all current configuration values
    func debugPrintAllValues() {
        print("🔍 All Environment Values:")
        
        let environment = ProcessInfo.processInfo.environment
        for (key, value) in environment.sorted(by: { $0.key < $1.key }) {
            if key.hasPrefix("OPENAI_") || key.hasPrefix("DEBUG_") || 
               key.hasPrefix("LOG_") || key.hasPrefix("MAX_") ||
               key.hasPrefix("ENABLE_") || key.hasPrefix("DEFAULT_") {
                print("  \(key) = \(value)")
            }
        }
    }
    
    /// Validates configuration and reports issues
    func validateConfiguration() -> [String] {
        var issues: [String] = []
        
        // Check critical configuration
        if maxConcurrentTTS <= 0 {
            issues.append("MAX_CONCURRENT_TTS must be positive")
        }
        
        if requestTimeout <= 0 {
            issues.append("REQUEST_TIMEOUT must be positive")
        }
        
        if maxEPUBSize <= 0 {
            issues.append("MAX_EPUB_SIZE must be positive")
        }
        
        return issues
    }
}
#endif
