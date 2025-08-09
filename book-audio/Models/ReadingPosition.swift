//
//  ReadingPosition.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation

/// Represents the current reading/listening position within a book
/// Placeholder implementation for tracking progress
@available(iOS 15.0, *)
struct ReadingPosition: Codable, Equatable, Hashable {
    
    let bookId: UUID
    let chapterId: UUID
    let chapterNumber: Int
    let timeOffset: TimeInterval
    let timestamp: Date
    
    /// Creates a new reading position
    init(
        bookId: UUID,
        chapterId: UUID,
        chapterNumber: Int,
        timeOffset: TimeInterval = 0
    ) {
        self.bookId = bookId
        self.chapterId = chapterId
        self.chapterNumber = chapterNumber
        self.timeOffset = timeOffset
        self.timestamp = Date()
    }
    
    /// Creates a position at the beginning of a book
    static func bookStart(bookId: UUID, firstChapterId: UUID) -> ReadingPosition {
        return ReadingPosition(
            bookId: bookId,
            chapterId: firstChapterId,
            chapterNumber: 1,
            timeOffset: 0
        )
    }
}
