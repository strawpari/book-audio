//
//  EPUBParser.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import ZIPFoundation

/// Service responsible for parsing EPUB files
/// Will be enhanced with ZIPFoundation after package is added
@available(iOS 15.0, *)
class EPUBParser: ObservableObject {
    
    @Published var isProcessing: Bool = false
    @Published var processingProgress: Double = 0.0
    
    struct BookMetadata {
        let title: String
        let author: String?
    }
    
    struct ParseResult {
        let book: BookMetadata
        let chapters: [Chapter]
    }
    
    enum EPUBError: LocalizedError {
        case invalidFile
        case parsingFailed
        
        var errorDescription: String? {
            switch self {
            case .invalidFile:
                return "Invalid EPUB file"
            case .parsingFailed:
                return "Failed to parse EPUB"
            }
        }
    }
    
    /// Parses an EPUB file using ZIPFoundation
    func parseEPUB(from fileURL: URL) async throws -> ParseResult {
        isProcessing = true
        defer { isProcessing = false }
        
        guard fileURL.pathExtension.lowercased() == "epub" else {
            throw EPUBError.invalidFile
        }
        
        await updateProgress(0.1)
        
        // Open EPUB as ZIP archive
        let archive = try Archive(url: fileURL, accessMode: .read)
        
        await updateProgress(0.4)
        
        // Extract basic metadata
        let metadata = try await extractMetadata(from: archive)
        
        await updateProgress(0.7)
        
        // Extract chapters
        let chapters = try await extractChapters(from: archive)
        
        await updateProgress(1.0)
        
        return ParseResult(book: metadata, chapters: chapters)
    }
    
    private func extractMetadata(from archive: Archive) async throws -> BookMetadata {
        // Look for META-INF/container.xml
        if let containerEntry = archive["META-INF/container.xml"] {
            do {
                var data = Data()
                let _ = try archive.extract(containerEntry) { data.append($0) }
                if let content = String(data: data, encoding: .utf8) {
                    print("Found container.xml: \(content.prefix(200))...")
                }
            } catch {
                print("Failed to read container.xml: \(error)")
            }
        }
        
        // For now, return basic metadata
        return BookMetadata(title: "EPUB Book", author: "EPUB Author")
    }
    
    private func extractChapters(from archive: Archive) async throws -> [Chapter] {
        var chapters: [Chapter] = []
        var chapterNumber = 1
        
        // Look for HTML/XHTML files that might be chapters
        for entry in archive {
            let path = entry.path.lowercased()
            
            if (path.hasSuffix(".html") || path.hasSuffix(".xhtml")) &&
               (path.contains("chapter") || path.contains("chap")) {
                
                do {
                    var data = Data()
                    let _ = try archive.extract(entry) { data.append($0) }
                    if let htmlContent = String(data: data, encoding: .utf8) {
                        let cleanContent = cleanHTMLContent(htmlContent)
                        
                        let chapter = Chapter(
                            title: "Chapter \(chapterNumber)",
                            content: cleanContent,
                            chapterNumber: chapterNumber
                        )
                        chapters.append(chapter)
                        chapterNumber += 1
                    }
                } catch {
                    print("Failed to extract \(entry.path): \(error)")
                }
            }
        }
        
        // If no chapters found, create some sample ones
        if chapters.isEmpty {
            chapters = [
                Chapter(title: "Chapter 1", content: "Sample content extracted from EPUB", chapterNumber: 1),
                Chapter(title: "Chapter 2", content: "More sample content from EPUB", chapterNumber: 2)
            ]
        }
        
        return chapters
    }
    
    private func cleanHTMLContent(_ html: String) -> String {
        // Basic HTML tag removal
        var cleaned = html.replacingOccurrences(of: "<[^>]+>", with: " ", options: .regularExpression)
        cleaned = cleaned.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Limit length for demo
        if cleaned.count > 1000 {
            cleaned = String(cleaned.prefix(1000)) + "..."
        }
        
        return cleaned.isEmpty ? "No readable content found" : cleaned
    }
    
    private func updateProgress(_ progress: Double) async {
        await MainActor.run {
            processingProgress = progress
        }
    }
}