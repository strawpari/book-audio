//
//  Chapter.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation

/// Represents a single chapter within an EPUB book
/// Placeholder implementation for chapter data
@available(iOS 15.0, *)
struct Chapter: Codable, Identifiable, Hashable {
    
    let id: UUID
    let title: String
    let content: String
    let chapterNumber: Int
    let wordCount: Int
    let estimatedDuration: TimeInterval
    
    /// Creates a new chapter
    init(title: String, content: String, chapterNumber: Int) {
        self.id = UUID()
        self.title = title
        self.content = content
        self.chapterNumber = chapterNumber
        self.wordCount = content.components(separatedBy: .whitespacesAndNewlines).filter { !$0.isEmpty }.count
        self.estimatedDuration = Double(wordCount) / 200.0 * 60.0 // 200 words per minute
    }
}

// MARK: - Collection Extensions

extension Array where Element == Chapter {
    
    /// Returns the total word count for all chapters
    var totalWordCount: Int {
        return self.reduce(0) { $0 + $1.wordCount }
    }
    
    /// Returns the total estimated duration for all chapters
    var totalEstimatedDuration: TimeInterval {
        return self.reduce(0) { $0 + $1.estimatedDuration }
    }
}