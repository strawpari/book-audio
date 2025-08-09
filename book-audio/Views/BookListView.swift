//
//  BookListView.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import SwiftUI
import CoreData

/// View displaying a list of imported books with their conversion status
/// Provides navigation to individual book details and management options
@available(iOS 15.0, *)
struct BookListView: View {
    
    // MARK: - Core Data
    
    @Environment(\.managedObjectContext) private var viewContext
    
    @FetchRequest(
        sortDescriptors: [NSSortDescriptor(keyPath: \Book.updatedAt, ascending: false)],
        animation: .default
    )
    private var books: FetchedResults<Book>
    
    // MARK: - State
    
    @State private var showingImportSheet = false
    @State private var selectedBook: Book?
    @State private var showingDeleteAlert = false
    @State private var bookToDelete: Book?
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            Group {
                if books.isEmpty {
                    emptyStateView
                } else {
                    bookListContent
                }
            }
            .navigationTitle("My Books")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        showingImportSheet = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $showingImportSheet) {
                // TODO: Import book view will be implemented here
                Text("Import Book Feature Coming Soon")
                    .padding()
            }
            .alert("Delete Book", isPresented: $showingDeleteAlert) {
                Button("Delete", role: .destructive) {
                    if let book = bookToDelete {
                        deleteBook(book)
                    }
                }
                Button("Cancel", role: .cancel) {}
            } message: {
                Text("Are you sure you want to delete this book? This action cannot be undone.")
            }
        }
    }
    
    // MARK: - Empty State
    
    private var emptyStateView: some View {
        VStack(spacing: 20) {
            Image(systemName: "book.circle")
                .font(.system(size: 60))
                .foregroundColor(.secondary)
            
            Text("No Books Yet")
                .font(.title2)
                .fontWeight(.semibold)
            
            Text("Import your first EPUB file to get started converting books to audiobooks.")
                .font(.body)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Button {
                showingImportSheet = true
            } label: {
                Label("Import Book", systemImage: "plus.circle.fill")
                    .font(.headline)
                    .foregroundColor(.white)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
    
    // MARK: - Book List
    
    private var bookListContent: some View {
        List {
            ForEach(books) { book in
                BookRowView(book: book) {
                    selectedBook = book
                } onDelete: {
                    bookToDelete = book
                    showingDeleteAlert = true
                }
            }
            .onDelete(perform: deleteBooks)
        }
        .refreshable {
            // TODO: Implement refresh functionality
        }
    }
    
    // MARK: - Actions
    
    private func deleteBooks(offsets: IndexSet) {
        withAnimation {
            offsets.map { books[$0] }.forEach(viewContext.delete)
            
            do {
                try viewContext.save()
            } catch {
                // Handle error
                print("Error deleting books: \(error)")
            }
        }
    }
    
    private func deleteBook(_ book: Book) {
        withAnimation {
            viewContext.delete(book)
            
            do {
                try viewContext.save()
            } catch {
                print("Error deleting book: \(error)")
            }
        }
    }
}

// MARK: - Book Row View

@available(iOS 15.0, *)
struct BookRowView: View {
    
    let book: Book
    let onTap: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack {
            // Book Icon
            RoundedRectangle(cornerRadius: 8)
                .fill(Color.blue.opacity(0.1))
                .frame(width: 60, height: 80)
                .overlay(
                    Image(systemName: "book.fill")
                        .font(.title2)
                        .foregroundColor(.blue)
                )
            
            // Book Info
            VStack(alignment: .leading, spacing: 4) {
                Text(book.title)
                    .font(.headline)
                    .lineLimit(2)
                
                if let author = book.author {
                    Text(author)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
                
                HStack {
                    // Progress indicator
                    if book.isCompleted {
                        Label("Completed", systemImage: "checkmark.circle.fill")
                            .font(.caption)
                            .foregroundColor(.green)
                    } else if book.currentPosition > 0 {
                        Label("\(book.progressPercentage)", systemImage: "play.circle")
                            .font(.caption)
                            .foregroundColor(.orange)
                    } else {
                        Label("Not started", systemImage: "circle")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    
                    Spacer()
                    
                    Text(book.updatedAt.relativeTimeString)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
            
            // Chevron
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .contentShape(Rectangle())
        .onTapGesture {
            onTap()
        }
        .contextMenu {
            Button {
                onTap()
            } label: {
                Label("Open", systemImage: "book.open")
            }
            
            Divider()
            
            Button(role: .destructive) {
                onDelete()
            } label: {
                Label("Delete", systemImage: "trash")
            }
        }
    }
}

// MARK: - Preview

#Preview {
    BookListView()
        .environment(\.managedObjectContext, CoreDataStack.shared.mainContext)
}
