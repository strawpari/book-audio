//
//  Extensions.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import Foundation
import SwiftUI
import AVFoundation

// MARK: - String Extensions

extension String {
    
    /// Returns word count for the string
    var wordCount: Int {
        let words = self.components(separatedBy: .whitespacesAndNewlines)
        return words.filter { !$0.isEmpty }.count
    }
    
    /// Returns character count excluding whitespace
    var characterCountExcludingSpaces: Int {
        return self.replacingOccurrences(of: " ", with: "").count
    }
    
    /// Estimated reading time in minutes based on average reading speed
    var estimatedReadingTime: TimeInterval {
        let wordsPerMinute: Double = 200.0
        let minutes = Double(wordCount) / wordsPerMinute
        return minutes * 60.0 // Convert to seconds
    }
    
    /// Removes HTML tags from string
    var strippedHTML: String {
        return self.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
    }
    
    /// Trims whitespace and newlines
    var trimmed: String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Returns true if string contains only whitespace
    var isWhitespace: Bool {
        return self.trimmed.isEmpty
    }
    
    /// Safely truncates string to specified length with ellipsis
    func truncated(to length: Int, trailing: String = "...") -> String {
        guard self.count > length else { return self }
        return String(self.prefix(length)) + trailing
    }
    
    /// Capitalizes first letter of each word
    var titleCased: String {
        return self.capitalized
    }
    
    /// Converts string to valid filename by removing invalid characters
    var validFileName: String {
        let invalidCharacters = CharacterSet(charactersIn: "\\/:*?\"<>|")
        return self.components(separatedBy: invalidCharacters).joined(separator: "")
    }
    
    /// Splits text into chunks of specified size for TTS processing
    func chunked(maxLength: Int) -> [String] {
        guard self.count > maxLength else { return [self] }
        
        var chunks: [String] = []
        var currentIndex = self.startIndex
        
        while currentIndex < self.endIndex {
            let endIndex = self.index(currentIndex, offsetBy: maxLength, limitedBy: self.endIndex) ?? self.endIndex
            let chunk = String(self[currentIndex..<endIndex])
            chunks.append(chunk)
            currentIndex = endIndex
        }
        
        return chunks
    }
    
    /// Validates if string is a valid EPUB file path
    var isValidEPUBPath: Bool {
        return self.lowercased().hasSuffix(".epub") && !self.isEmpty
    }
}

// MARK: - Date Extensions

extension Date {
    
    /// Returns relative time string (e.g., "2 hours ago")
    var relativeTimeString: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .full
        return formatter.localizedString(for: self, relativeTo: Date())
    }
    
    /// Returns formatted date string for display
    var displayString: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return formatter.string(from: self)
    }
    
    /// Returns date formatted for file names (YYYY-MM-DD)
    var fileNameString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: self)
    }
    
    /// Returns true if date is today
    var isToday: Bool {
        return Calendar.current.isDateInToday(self)
    }
    
    /// Returns true if date is within the last week
    var isThisWeek: Bool {
        let calendar = Calendar.current
        let weekAgo = calendar.date(byAdding: .weekOfYear, value: -1, to: Date()) ?? Date()
        return self >= weekAgo
    }
}

// MARK: - TimeInterval Extensions

extension TimeInterval {
    
    /// Returns formatted time string (e.g., "1:23:45" or "23:45")
    var formattedTime: String {
        let hours = Int(self) / 3600
        let minutes = Int(self) % 3600 / 60
        let seconds = Int(self) % 60
        
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%d:%02d", minutes, seconds)
        }
    }
    
    /// Returns short formatted time string (e.g., "1h 23m" or "23m")
    var shortFormattedTime: String {
        let hours = Int(self) / 3600
        let minutes = Int(self) % 3600 / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
    
    /// Returns reading time estimate string
    var readingTimeString: String {
        let minutes = Int(self / 60)
        if minutes < 1 {
            return "Less than 1 minute"
        } else if minutes == 1 {
            return "1 minute"
        } else if minutes < 60 {
            return "\(minutes) minutes"
        } else {
            let hours = minutes / 60
            let remainingMinutes = minutes % 60
            if remainingMinutes == 0 {
                return hours == 1 ? "1 hour" : "\(hours) hours"
            } else {
                return "\(hours)h \(remainingMinutes)m"
            }
        }
    }
}

// MARK: - URL Extensions

extension URL {
    
    /// Returns file size in bytes
    var fileSize: Int64 {
        do {
            let resourceValues = try self.resourceValues(forKeys: [.fileSizeKey])
            return Int64(resourceValues.fileSize ?? 0)
        } catch {
            return 0
        }
    }
    
    /// Returns formatted file size string
    var formattedFileSize: String {
        return ByteCountFormatter.string(fromByteCount: fileSize, countStyle: .file)
    }
    
    /// Returns file creation date
    var creationDate: Date? {
        do {
            let resourceValues = try self.resourceValues(forKeys: [.creationDateKey])
            return resourceValues.creationDate
        } catch {
            return nil
        }
    }
    
    /// Returns file modification date
    var modificationDate: Date? {
        do {
            let resourceValues = try self.resourceValues(forKeys: [.contentModificationDateKey])
            return resourceValues.contentModificationDate
        } catch {
            return nil
        }
    }
    
    /// Returns true if file exists
    var exists: Bool {
        return FileManager.default.fileExists(atPath: self.path)
    }
    
    /// Returns true if URL points to a directory
    var isDirectory: Bool {
        do {
            let resourceValues = try self.resourceValues(forKeys: [.isDirectoryKey])
            return resourceValues.isDirectory ?? false
        } catch {
            return false
        }
    }
}

// MARK: - FileManager Extensions

extension FileManager {
    
    /// Returns the app's documents directory URL
    var documentsDirectory: URL {
        return urls(for: .documentDirectory, in: .userDomainMask).first!
    }
    
    /// Returns the app's cache directory URL
    var cacheDirectory: URL {
        return urls(for: .cachesDirectory, in: .userDomainMask).first!
    }
    
    /// Returns the app's temporary directory URL
    var temporaryDirectory: URL {
        return URL(fileURLWithPath: NSTemporaryDirectory())
    }
    
    /// Creates directory if it doesn't exist
    func createDirectoryIfNeeded(at url: URL) throws {
        if !fileExists(atPath: url.path) {
            try createDirectory(at: url, withIntermediateDirectories: true)
        }
    }
    
    /// Returns size of directory in bytes
    func directorySize(at url: URL) -> Int64 {
        guard let enumerator = enumerator(at: url, includingPropertiesForKeys: [.fileSizeKey]) else {
            return 0
        }
        
        var totalSize: Int64 = 0
        for case let fileURL as URL in enumerator {
            totalSize += fileURL.fileSize
        }
        
        return totalSize
    }
    
    /// Clears directory contents
    func clearDirectory(at url: URL) throws {
        let contents = try contentsOfDirectory(at: url, includingPropertiesForKeys: nil)
        for fileURL in contents {
            try removeItem(at: fileURL)
        }
    }
}

// MARK: - Color Extensions

extension Color {
    
    /// Creates color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }
        
        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue:  Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
    
    /// Returns hex string representation of color
    var hexString: String {
        guard let components = cgColor?.components, components.count >= 3 else {
            return "#000000"
        }
        
        let r = Float(components[0])
        let g = Float(components[1])
        let b = Float(components[2])
        
        return String(format: "#%02lX%02lX%02lX",
                     lroundf(r * 255),
                     lroundf(g * 255),
                     lroundf(b * 255))
    }
}

// MARK: - View Extensions

@available(iOS 15.0, *)
extension View {
    
    /// Applies conditional modifier
    @ViewBuilder func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }
    
    /// Applies rounded corners with specified radius
    func cornerRadius(_ radius: CGFloat, corners: UIRectCorner) -> some View {
        clipShape(RoundedCorner(radius: radius, corners: corners))
    }
    
    /// Adds loading overlay
    func loading(_ isLoading: Bool) -> some View {
        overlay(
            Group {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle())
                        .scaleEffect(1.2)
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                        .background(Color.black.opacity(0.3))
                }
            }
        )
    }
    
    /// Adds error alert
    func errorAlert(error: Binding<Error?>) -> some View {
        alert("Error", isPresented: .constant(error.wrappedValue != nil)) {
            Button("OK") {
                error.wrappedValue = nil
            }
        } message: {
            Text(error.wrappedValue?.localizedDescription ?? "An unknown error occurred")
        }
    }
}

// MARK: - Custom Shape for Rounded Corners

@available(iOS 15.0, *)
struct RoundedCorner: Shape {
    var radius: CGFloat = .infinity
    var corners: UIRectCorner = .allCorners

    func path(in rect: CGRect) -> Path {
        let path = UIBezierPath(
            roundedRect: rect,
            byRoundingCorners: corners,
            cornerRadii: CGSize(width: radius, height: radius)
        )
        return Path(path.cgPath)
    }
}

// MARK: - Array Extensions

extension Array {
    
    /// Safe access to array elements by index
    subscript(safe index: Index) -> Element? {
        return indices.contains(index) ? self[index] : nil
    }
    
    /// Removes duplicate elements while preserving order
    func removingDuplicates<T: Hashable>(by keyPath: KeyPath<Element, T>) -> [Element] {
        var seen = Set<T>()
        return filter { seen.insert($0[keyPath: keyPath]).inserted }
    }
    
    /// Chunks array into smaller arrays of specified size
    func chunked(into size: Int) -> [[Element]] {
        return stride(from: 0, to: count, by: size).map {
            Array(self[$0..<Swift.min($0 + size, count)])
        }
    }
}

// MARK: - UserDefaults Extensions

extension UserDefaults {
    
    /// Safely retrieves and sets values for common app settings
    subscript<T>(key: String) -> T? where T: Codable {
        get {
            guard let data = data(forKey: key) else { return nil }
            return try? JSONDecoder().decode(T.self, from: data)
        }
        set {
            guard let newValue = newValue else {
                removeObject(forKey: key)
                return
            }
            
            if let data = try? JSONEncoder().encode(newValue) {
                set(data, forKey: key)
            }
        }
    }
    
    /// Returns bool value with default
    func bool(forKey key: String, default defaultValue: Bool) -> Bool {
        guard object(forKey: key) != nil else { return defaultValue }
        return bool(forKey: key)
    }
    
    /// Returns float value with default
    func float(forKey key: String, default defaultValue: Float) -> Float {
        guard object(forKey: key) != nil else { return defaultValue }
        return float(forKey: key)
    }
}

// MARK: - Error Extensions

extension Error {
    
    /// Returns user-friendly error message
    var userFriendlyMessage: String {
        if let localizedError = self as? LocalizedError {
            return localizedError.errorDescription ?? localizedDescription
        }
        return localizedDescription
    }
}

// MARK: - Bundle Extensions

extension Bundle {
    
    /// Returns app version string
    var appVersion: String {
        return infoDictionary?["CFBundleShortVersionString"] as? String ?? "Unknown"
    }
    
    /// Returns build number string
    var buildNumber: String {
        return infoDictionary?["CFBundleVersion"] as? String ?? "Unknown"
    }
    
    /// Returns full version string (version + build)
    var fullVersion: String {
        return "\(appVersion) (\(buildNumber))"
    }
}
