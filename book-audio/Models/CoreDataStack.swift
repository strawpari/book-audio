//
//  CoreDataStack.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import CoreData

/// Core Data stack manager for the Book Audio app
/// Handles persistent store setup, context management, and data operations
@available(iOS 15.0, *)
class CoreDataStack: ObservableObject {
    
    // MARK: - Singleton
    
    static let shared = CoreDataStack()
    
    // MARK: - Properties
    
    /// Main managed object context for UI operations
    lazy var mainContext: NSManagedObjectContext = {
        let context = persistentContainer.viewContext
        context.automaticallyMergesChangesFromParent = true
        return context
    }()
    
    /// Background context for heavy operations
    lazy var backgroundContext: NSManagedObjectContext = {
        let context = persistentContainer.newBackgroundContext()
        context.automaticallyMergesChangesFromParent = true
        return context
    }()
    
    // MARK: - Core Data Stack
    
    lazy var persistentContainer: NSPersistentContainer = {
        let container = NSPersistentContainer(name: Constants.CoreData.modelName)
        
        // Configure persistent store description
        let storeDescription = container.persistentStoreDescriptions.first
        storeDescription?.shouldInferMappingModelAutomatically = true
        storeDescription?.shouldMigrateStoreAutomatically = true
        storeDescription?.type = NSSQLiteStoreType
        
        container.loadPersistentStores { [weak self] (storeDescription, error) in
            if let error = error as NSError? {
                // Log error and handle gracefully
                print("CoreData Error: \(error), \(error.userInfo)")
                self?.handlePersistentStoreError(error)
            } else {
                print("CoreData: Successfully loaded persistent store")
            }
        }
        
        // Configure automatic merging
        container.viewContext.automaticallyMergesChangesFromParent = true
        
        return container
    }()
    
    // MARK: - Initialization
    
    private init() {
        setupNotificationObservers()
    }
    
    // MARK: - Context Management
    
    /// Creates a new background context for heavy operations
    func newBackgroundContext() -> NSManagedObjectContext {
        let context = persistentContainer.newBackgroundContext()
        context.automaticallyMergesChangesFromParent = true
        return context
    }
    
    /// Performs operations on the main context
    func performOnMain<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            mainContext.perform {
                do {
                    let result = try block(self.mainContext)
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    /// Performs operations on a background context
    func performInBackground<T>(_ block: @escaping (NSManagedObjectContext) throws -> T) async throws -> T {
        return try await withCheckedThrowingContinuation { continuation in
            let context = newBackgroundContext()
            context.perform {
                do {
                    let result = try block(context)
                    continuation.resume(returning: result)
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }
    
    // MARK: - Save Operations
    
    /// Saves the main context if it has changes
    func saveMainContext() throws {
        guard mainContext.hasChanges else { return }
        
        try mainContext.save()
        print("CoreData: Main context saved successfully")
    }
    
    /// Saves the background context if it has changes
    func saveBackgroundContext(_ context: NSManagedObjectContext) throws {
        guard context.hasChanges else { return }
        
        try context.save()
        print("CoreData: Background context saved successfully")
    }
    
    /// Saves all contexts (background first, then main)
    func saveAllContexts() throws {
        // Save background contexts first
        persistentContainer.performBackgroundTask { context in
            if context.hasChanges {
                do {
                    try context.save()
                } catch {
                    print("CoreData Error saving background context: \(error)")
                }
            }
        }
        
        // Then save main context
        if mainContext.hasChanges {
            try mainContext.save()
        }
    }
    
    // MARK: - Fetch Operations
    
    /// Fetches all books sorted by update date
    func fetchAllBooks() throws -> [Book] {
        let request = Book.fetchAllBooks()
        return try mainContext.fetch(request)
    }
    
    /// Fetches books with completion status
    func fetchBooks(completed: Bool) throws -> [Book] {
        let request = Book.fetchBooks(completed: completed)
        return try mainContext.fetch(request)
    }
    
    /// Fetches a book by ID
    func fetchBook(withId id: UUID) throws -> Book? {
        let request: NSFetchRequest<Book> = Book.fetchRequest()
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        
        return try mainContext.fetch(request).first
    }
    
    // MARK: - Book Operations
    
    /// Creates a new book entity
    func createBook(title: String, author: String?, filePath: String) -> Book {
        let book = Book(context: mainContext)
        book.title = title
        book.author = author
        book.filePath = filePath
        
        return book
    }
    
    /// Deletes a book entity
    func deleteBook(_ book: Book) throws {
        mainContext.delete(book)
        try saveMainContext()
    }
    
    /// Deletes all books
    func deleteAllBooks() throws {
        let request: NSFetchRequest<NSFetchRequestResult> = Book.fetchRequest()
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: request)
        
        try persistentContainer.persistentStoreCoordinator.execute(deleteRequest, with: mainContext)
        try saveMainContext()
    }
    
    // MARK: - Error Handling
    
    private func handlePersistentStoreError(_ error: NSError) {
        // In a production app, you might want to:
        // 1. Show user-friendly error message
        // 2. Attempt to recover by deleting and recreating the store
        // 3. Report error to crash analytics
        
        print("CoreData Fatal Error: \(error)")
        
        #if DEBUG
        // In debug mode, crash to help identify issues early
        fatalError("CoreData error: \(error)")
        #else
        // In production, attempt recovery
        attemptStoreRecovery()
        #endif
    }
    
    private func attemptStoreRecovery() {
        print("CoreData: Attempting store recovery...")
        
        // Remove existing store files
        guard let storeURL = persistentContainer.persistentStoreDescriptions.first?.url else {
            return
        }
        
        do {
            try persistentContainer.persistentStoreCoordinator.destroyPersistentStore(
                at: storeURL,
                ofType: NSSQLiteStoreType,
                options: nil
            )
            
            // Reload the persistent store
            persistentContainer.loadPersistentStores { (storeDescription, error) in
                if let error = error {
                    print("CoreData: Recovery failed: \(error)")
                } else {
                    print("CoreData: Recovery successful")
                }
            }
        } catch {
            print("CoreData: Recovery attempt failed: \(error)")
        }
    }
    
    // MARK: - Notification Observers
    
    private func setupNotificationObservers() {
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(contextDidSave),
            name: .NSManagedObjectContextDidSave,
            object: nil
        )
    }
    
    @objc private func contextDidSave(_ notification: Notification) {
        guard let context = notification.object as? NSManagedObjectContext,
              context !== mainContext else {
            return
        }
        
        // Merge changes to main context on main queue
        DispatchQueue.main.async {
            self.mainContext.mergeChanges(fromContextDidSave: notification)
        }
    }
    
    deinit {
        NotificationCenter.default.removeObserver(self)
    }
}

// MARK: - Batch Operations

extension CoreDataStack {
    
    /// Batch update operation
    func batchUpdate<T: NSManagedObject>(
        entityType: T.Type,
        predicate: NSPredicate? = nil,
        propertiesToUpdate: [String: Any]
    ) throws {
        let request = NSBatchUpdateRequest(entityName: String(describing: entityType))
        request.predicate = predicate
        request.propertiesToUpdate = propertiesToUpdate
        request.resultType = .updatedObjectsCountResultType
        
        try persistentContainer.persistentStoreCoordinator.execute(request, with: mainContext)
        
        // Refresh objects in context
        mainContext.refreshAllObjects()
    }
    
    /// Batch delete operation
    func batchDelete<T: NSManagedObject>(
        entityType: T.Type,
        predicate: NSPredicate? = nil
    ) throws {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: entityType))
        fetchRequest.predicate = predicate
        
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        deleteRequest.resultType = .resultTypeObjectIDs
        
        let result = try persistentContainer.persistentStoreCoordinator.execute(deleteRequest, with: mainContext)
        
        // Merge deletions into context
        if let deleteResult = result as? NSBatchDeleteResult,
           let objectIDs = deleteResult.result as? [NSManagedObjectID] {
            let changes = [NSDeletedObjectsKey: objectIDs]
            NSManagedObjectContext.mergeChanges(fromRemoteContextSave: changes, into: [mainContext])
        }
    }
}

// MARK: - Migration Support

extension CoreDataStack {
    
    /// Checks if migration is needed
    var needsMigration: Bool {
        guard let storeURL = persistentContainer.persistentStoreDescriptions.first?.url,
              FileManager.default.fileExists(atPath: storeURL.path) else {
            return false
        }
        
        do {
            let metadata = try NSPersistentStoreCoordinator.metadataForPersistentStore(
                ofType: NSSQLiteStoreType,
                at: storeURL,
                options: nil
            )
            
            let model = persistentContainer.managedObjectModel
            return !model.isConfiguration(withName: nil, compatibleWithStoreMetadata: metadata)
        } catch {
            print("CoreData: Error checking migration: \(error)")
            return false
        }
    }
    
    /// Performs manual migration if needed
    func performMigrationIfNeeded() throws {
        if needsMigration {
            print("CoreData: Migration needed")
            // Implementation for custom migration logic would go here
        }
    }
}
