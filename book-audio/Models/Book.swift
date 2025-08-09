//
//  Book.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import CoreData

/// Core Data entity representing a book in the EPUB audiobook converter
/// Manages book metadata, file paths, and reading progress
@available(iOS 15.0, *)
@objc(Book)
public class Book: NSManagedObject {
    
    // MARK: - Core Data Properties
    
    @NSManaged public var id: UUID
    @NSManaged public var title: String
    @NSManaged public var author: String?
    @NSManaged public var filePath: String
    @NSManaged public var currentPosition: Int32
    @NSManaged public var createdAt: Date
    @NSManaged public var updatedAt: Date
    @NSManaged public var totalChapters: Int32
    @NSManaged public var isCompleted: Bool
    @NSManaged public var duration: Double // Total estimated duration in seconds
    
    // MARK: - Computed Properties
    
    /// Progress percentage (0.0 to 1.0)
    var progress: Double {
        guard totalChapters > 0 else { return 0.0 }
        return Double(currentPosition) / Double(totalChapters)
    }
    
    /// Formatted progress percentage
    var progressPercentage: String {
        return String(format: "%.1f%%", progress * 100)
    }
    
    // MARK: - Initialization
    
    public override func awakeFromInsert() {
        super.awakeFromInsert()
        
        id = UUID()
        createdAt = Date()
        updatedAt = Date()
        currentPosition = 0
        totalChapters = 0
        isCompleted = false
        duration = 0.0
    }
    
    // MARK: - Public Methods
    
    /// Updates the reading position and marks the book as updated
    /// - Parameter position: The new chapter position
    func updatePosition(to position: Int32) {
        currentPosition = position
        updatedAt = Date()
        
        if position >= totalChapters && totalChapters > 0 {
            isCompleted = true
        }
    }
    
    /// Resets the book's reading progress
    func resetProgress() {
        currentPosition = 0
        isCompleted = false
        updatedAt = Date()
    }
}

// MARK: - Core Data Generated Accessors

extension Book {
    
    @nonobjc public class func fetchRequest() -> NSFetchRequest<Book> {
        return NSFetchRequest<Book>(entityName: "Book")
    }
    
    /// Fetch all books sorted by most recently updated
    @nonobjc public class func fetchAllBooks() -> NSFetchRequest<Book> {
        let request: NSFetchRequest<Book> = Book.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Book.updatedAt, ascending: false)]
        return request
    }
    
    /// Fetch books by completion status
    @nonobjc public class func fetchBooks(completed: Bool) -> NSFetchRequest<Book> {
        let request: NSFetchRequest<Book> = Book.fetchRequest()
        request.predicate = NSPredicate(format: "isCompleted == %@", NSNumber(value: completed))
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Book.updatedAt, ascending: false)]
        return request
    }
}

// MARK: - Identifiable Conformance

extension Book: Identifiable {
    // Uses the existing 'id' property for Identifiable conformance
}
