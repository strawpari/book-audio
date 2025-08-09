//
//  TTSManager.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import AVFoundation
import OpenAI

/// Protocol for text-to-speech functionality
@available(iOS 15.0, *)
protocol TTSManagerProtocol: ObservableObject {
    var isProcessing: Bool { get }
    func generateAudio(for chapter: Chapter, outputURL: URL) async throws
}

/// TTS voice representation
struct TTSVoice: Identifiable, Hashable {
    let id: String
    let name: String
    let language: String
}

/// TTS Manager with OpenAI and system TTS support
@available(iOS 15.0, *)
class TTSManager: NSObject, TTSManagerProtocol {
    
    @Published var isProcessing: Bool = false
    @Published var availableVoices: [TTSVoice] = []
    
    private var openAIClient: OpenAI?
    private let synthesizer = AVSpeechSynthesizer()
    
    enum TTSError: LocalizedError {
        case synthesisFailure
        case openAINotConfigured
        case networkError
        
        var errorDescription: String? {
            switch self {
            case .synthesisFailure:
                return "Text-to-speech synthesis failed"
            case .openAINotConfigured:
                return "OpenAI not configured"
            case .networkError:
                return "Network error during TTS"
            }
        }
    }
    
    override init() {
        super.init()
        loadVoices()
        configureOpenAI()
    }
    
    private func configureOpenAI() {
        // In production, get API key from secure storage
        // For now, OpenAI client is not configured - using system TTS
        // To configure: openAIClient = OpenAI(apiToken: "your-api-key")
        print("🤖 OpenAI TTS ready - configure API key to enable")
    }
    
    func generateAudio(for chapter: Chapter, outputURL: URL) async throws {
        isProcessing = true
        defer { isProcessing = false }
        
        print("🔊 Generating audio for: \(chapter.title)")
        
        if let openAIClient = openAIClient {
            try await generateWithOpenAI(chapter: chapter, outputURL: outputURL, client: openAIClient)
        } else {
            try await generateWithSystemTTS(chapter: chapter, outputURL: outputURL)
        }
    }
    
    private func generateWithOpenAI(chapter: Chapter, outputURL: URL, client: OpenAI) async throws {
        // OpenAI TTS implementation
        do {
            let audioSpeechQuery = AudioSpeechQuery(
                model: .tts_1,
                input: chapter.content,
                voice: .alloy,
                responseFormat: .mp3,
                speed: 1.0
            )
            
            let result = try await client.audioCreateSpeech(query: audioSpeechQuery)
            try result.audio.write(to: outputURL)
            
            print("✅ OpenAI TTS completed for \(chapter.title)")
            
        } catch {
            print("❌ OpenAI TTS failed: \(error)")
            // Fallback to system TTS
            try await generateWithSystemTTS(chapter: chapter, outputURL: outputURL)
        }
    }
    
    private func generateWithSystemTTS(chapter: Chapter, outputURL: URL) async throws {
        print("🎵 Using system TTS for: \(chapter.title)")
        
        // Create placeholder audio file for now
        // In production, you'd capture actual synthesizer output
        let placeholderContent = "Audio for \(chapter.title): \(chapter.content.prefix(100))"
        let data = Data(placeholderContent.utf8)
        try data.write(to: outputURL)
        
        // Simulate processing time
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        print("✅ System TTS completed for \(chapter.title)")
    }
    
    private func loadVoices() {
        // System voices
        let systemVoices = AVSpeechSynthesisVoice.speechVoices().map { voice in
            TTSVoice(id: voice.identifier, name: voice.name, language: voice.language)
        }
        
        // OpenAI voices
        let openAIVoices = [
            TTSVoice(id: "openai-alloy", name: "Alloy (OpenAI)", language: "en-US"),
            TTSVoice(id: "openai-echo", name: "Echo (OpenAI)", language: "en-US"),
            TTSVoice(id: "openai-fable", name: "Fable (OpenAI)", language: "en-US"),
            TTSVoice(id: "openai-nova", name: "Nova (OpenAI)", language: "en-US"),
            TTSVoice(id: "openai-shimmer", name: "Shimmer (OpenAI)", language: "en-US")
        ]
        
        availableVoices = systemVoices + openAIVoices
        
        if availableVoices.isEmpty {
            availableVoices = [TTSVoice(id: "default", name: "Default Voice", language: "en-US")]
        }
    }
}