//
//  book_audioApp.swift
//  book-audio
//
//  Created by Pari Gabriel on 8/9/25.
//

import SwiftUI
import CoreData

/// Main app entry point for the EPUB Audiobook Converter
/// Initializes Core Data stack and provides app-wide dependencies
@available(iOS 15.0, *)
@main
struct book_audioApp: App {
    
    // MARK: - Properties
    
    /// Core Data stack for persistent storage
    let coreDataStack = CoreDataStack.shared
    
    // MARK: - App Scene
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.managedObjectContext, coreDataStack.mainContext)
                .environmentObject(coreDataStack)
                .onAppear {
                    setupApp()
                }
        }
    }
    
    // MARK: - App Setup
    
    /// Performs initial app setup and configuration
    private func setupApp() {
        // Configure app-wide settings
        configureAppearance()
        
        // Perform any necessary migrations
        performMigrationIfNeeded()
        
        // Log app launch
        if Constants.Debug.enableVerboseLogging {
            print("📱 App launched successfully")
            print("🗄️ Core Data stack initialized")
            print("📁 Documents directory: \(FileManager.default.documentsDirectory.path)")
        }
    }
    
    /// Configures global app appearance
    private func configureAppearance() {
        // Configure navigation bar appearance
        let navigationBarAppearance = UINavigationBarAppearance()
        navigationBarAppearance.configureWithOpaqueBackground()
        
        UINavigationBar.appearance().standardAppearance = navigationBarAppearance
        UINavigationBar.appearance().compactAppearance = navigationBarAppearance
        UINavigationBar.appearance().scrollEdgeAppearance = navigationBarAppearance
        
        // Configure tab bar appearance if needed in future
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        
        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }
    
    /// Performs Core Data migration if needed
    private func performMigrationIfNeeded() {
        do {
            try coreDataStack.performMigrationIfNeeded()
        } catch {
            print("⚠️ Migration failed: \(error.localizedDescription)")
        }
    }
}
