//
//  APIConfiguration.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import Security

/// Manages API configuration and secure key storage for external services
/// Handles OpenAI API keys and other sensitive configuration data
@available(iOS 15.0, *)
class APIConfiguration {
    
    // MARK: - Singleton
    
    static let shared = APIConfiguration()
    
    // MARK: - Configuration Keys
    
    private enum ConfigKey: String, CaseIterable {
        case openAIAPIKey = "openai_api_key"
        case openAIModel = "openai_model"
        case openAIVoice = "openai_voice"
        case ttsProvider = "tts_provider"
    }
    
    // MARK: - TTS Provider Options
    
    enum TTSProvider: String, CaseIterable {
        case system = "system"
        case openAI = "openai"
        case hybrid = "hybrid"
        
        var displayName: String {
            switch self {
            case .system:
                return "System TTS"
            case .openAI:
                return "OpenAI TTS"
            case .hybrid:
                return "Hybrid (OpenAI + System)"
            }
        }
    }
    
    // MARK: - Properties
    
    /// Current TTS provider preference
    var ttsProvider: TTSProvider {
        get {
            let rawValue = UserDefaults.standard.string(forKey: ConfigKey.ttsProvider.rawValue) ?? TTSProvider.system.rawValue
            return TTSProvider(rawValue: rawValue) ?? .system
        }
        set {
            UserDefaults.standard.set(newValue.rawValue, forKey: ConfigKey.ttsProvider.rawValue)
        }
    }
    
    /// OpenAI model preference
    var openAIModel: String {
        get {
            return UserDefaults.standard.string(forKey: ConfigKey.openAIModel.rawValue) ?? "tts-1"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: ConfigKey.openAIModel.rawValue)
        }
    }
    
    /// OpenAI voice preference
    var openAIVoice: String {
        get {
            return UserDefaults.standard.string(forKey: ConfigKey.openAIVoice.rawValue) ?? "alloy"
        }
        set {
            UserDefaults.standard.set(newValue, forKey: ConfigKey.openAIVoice.rawValue)
        }
    }
    
    // MARK: - Initialization
    
    private init() {
        // Set default configuration on first launch
        setDefaultsIfNeeded()
    }
    
    // MARK: - API Key Management
    
    /// Retrieves OpenAI API key from Keychain
    /// - Returns: API key if available, nil otherwise
    func getOpenAIAPIKey() -> String? {
        return getKeychainValue(for: ConfigKey.openAIAPIKey.rawValue)
    }
    
    /// Stores OpenAI API key securely in Keychain
    /// - Parameter apiKey: The API key to store
    /// - Returns: True if successful, false otherwise
    @discardableResult
    func setOpenAIAPIKey(_ apiKey: String) -> Bool {
        return setKeychainValue(apiKey, for: ConfigKey.openAIAPIKey.rawValue)
    }
    
    /// Removes OpenAI API key from Keychain
    /// - Returns: True if successful, false otherwise
    @discardableResult
    func removeOpenAIAPIKey() -> Bool {
        return removeKeychainValue(for: ConfigKey.openAIAPIKey.rawValue)
    }
    
    /// Validates if OpenAI API key is configured and appears valid
    /// - Returns: True if key exists and has basic format validation
    func isOpenAIConfigured() -> Bool {
        guard let apiKey = getOpenAIAPIKey() else { return false }
        
        // Basic validation - OpenAI keys typically start with "sk-"
        return apiKey.hasPrefix("sk-") && apiKey.count > 20
    }
    
    // MARK: - Configuration Validation
    
    /// Validates current configuration and returns issues if any
    /// - Returns: Array of configuration issues, empty if all valid
    func validateConfiguration() -> [String] {
        var issues: [String] = []
        
        // Check TTS provider configuration
        switch ttsProvider {
        case .system:
            // System TTS always available, no additional validation needed
            break
            
        case .openAI:
            if !isOpenAIConfigured() {
                issues.append("OpenAI API key not configured or invalid")
            }
            
        case .hybrid:
            if !isOpenAIConfigured() {
                issues.append("OpenAI API key not configured for hybrid mode")
            }
        }
        
        return issues
    }
    
    /// Resets all configuration to defaults
    func resetToDefaults() {
        // Remove API keys from Keychain
        removeOpenAIAPIKey()
        
        // Reset UserDefaults
        for key in ConfigKey.allCases {
            UserDefaults.standard.removeObject(forKey: key.rawValue)
        }
        
        // Set defaults again
        setDefaultsIfNeeded()
    }
    
    // MARK: - Private Methods
    
    private func setDefaultsIfNeeded() {
        if UserDefaults.standard.object(forKey: ConfigKey.ttsProvider.rawValue) == nil {
            ttsProvider = .system
        }
        
        if UserDefaults.standard.object(forKey: ConfigKey.openAIModel.rawValue) == nil {
            openAIModel = "tts-1"
        }
        
        if UserDefaults.standard.object(forKey: ConfigKey.openAIVoice.rawValue) == nil {
            openAIVoice = "alloy"
        }
    }
    
    // MARK: - Keychain Operations
    
    private func getKeychainValue(for key: String) -> String? {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: Bundle.main.bundleIdentifier ?? "book-audio",
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        return value
    }
    
    @discardableResult
    private func setKeychainValue(_ value: String, for key: String) -> Bool {
        guard let data = value.data(using: .utf8) else { return false }
        
        // Delete existing item if it exists
        removeKeychainValue(for: key)
        
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: Bundle.main.bundleIdentifier ?? "book-audio",
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        
        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }
    
    @discardableResult
    private func removeKeychainValue(for key: String) -> Bool {
        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrAccount as String: key,
            kSecAttrService as String: Bundle.main.bundleIdentifier ?? "book-audio"
        ]
        
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}

// MARK: - Development Helpers

#if DEBUG
extension APIConfiguration {
    
    /// Sets a development API key for testing (DEBUG builds only)
    /// WARNING: Never use this in production builds
    func setDevelopmentAPIKey(_ key: String) {
        setOpenAIAPIKey(key)
    }
    
    /// Gets current configuration for debugging
    func debugDescription() -> String {
        let hasAPIKey = getOpenAIAPIKey() != nil
        let keyStatus = hasAPIKey ? "Configured" : "Not configured"
        
        return """
        API Configuration Debug Info:
        - TTS Provider: \(ttsProvider.displayName)
        - OpenAI Model: \(openAIModel)
        - OpenAI Voice: \(openAIVoice)
        - API Key Status: \(keyStatus)
        - Is OpenAI Configured: \(isOpenAIConfigured())
        - Validation Issues: \(validateConfiguration())
        """
    }
}
#endif
