// swift-tools-version: 5.9
//
//  Package.swift
//  book-audio
//
//  Swift Package Manager dependencies documentation for EPUB Audiobook Converter
//  This file documents the external dependencies used in the Xcode project
//

import PackageDescription

let package = Package(
    name: "book-audio",
    platforms: [
        .iOS(.v15)
    ],
    products: [
        .library(
            name: "book-audio",
            targets: ["book-audio"]
        ),
    ],
    dependencies: [
        // MARK: - EPUB and ZIP File Handling
        
        /// ZIPFoundation - Swift framework for creating, reading and modifying ZIP archive files
        /// Used for extracting and parsing EPUB files (which are ZIP archives with specific structure)
        /// Repository: https://github.com/weichsel/ZIPFoundation
        /// Version: Latest stable release
        .package(
            url: "https://github.com/weichsel/ZIPFoundation.git",
            from: "0.9.0"
        ),
        
        // MARK: - AI and Text-to-Speech Integration
        
        /// OpenAI Swift SDK by MacPaw - Swift SDK for OpenAI API
        /// Used for advanced text-to-speech capabilities and potential AI features
        /// Repository: https://github.com/MacPaw/OpenAI
        /// Version: Latest stable release
        .package(
            url: "https://github.com/MacPaw/OpenAI.git",
            from: "0.2.0"
        ),
        
        // MARK: - Additional Dependencies (Future Consideration)
        
        /// Note: Consider adding these packages in future iterations:
        /// 
        /// 1. XMLCoder - For parsing EPUB metadata and OPF files
        ///    .package(url: "https://github.com/CoreOffice/XMLCoder.git", from: "0.17.0")
        ///
        /// 2. SwiftSoup - For parsing HTML content in EPUB chapters
        ///    .package(url: "https://github.com/scinfu/SwiftSoup.git", from: "2.6.0")
        ///
        /// 3. Alamofire - For network requests if cloud features are added
        ///    .package(url: "https://github.com/Alamofire/Alamofire.git", from: "5.8.0")
        ///
        /// 4. KeychainSwift - For secure storage of API keys
        ///    .package(url: "https://github.com/evgenyneu/keychain-swift.git", from: "20.0.0")
    ],
    targets: [
        .target(
            name: "book-audio",
            dependencies: [
                // ZIP and file handling
                .product(name: "ZIPFoundation", package: "ZIPFoundation"),
                
                // AI and TTS integration
                .product(name: "OpenAI", package: "OpenAI"),
            ],
            path: "book-audio",
            sources: [
                "Models/",
                "Views/", 
                "Services/",
                "Utils/",
                "book_audioApp.swift"
            ],
            resources: [
                .process("Resources/"),
                .process("Assets.xcassets"),
                .process("BookAudioModel.xcdatamodeld")
            ]
        ),
        .testTarget(
            name: "book-audioTests",
            dependencies: [
                "book-audio",
                .product(name: "ZIPFoundation", package: "ZIPFoundation"),
                .product(name: "OpenAI", package: "OpenAI"),
            ],
            path: "book-audioTests"
        ),
        .testTarget(
            name: "book-audioUITests", 
            dependencies: [
                "book-audio"
            ],
            path: "book-audioUITests"
        )
    ]
)

// MARK: - Package Integration Notes

/*
 ## Integration with Xcode Project
 
 This Package.swift file serves as documentation for the dependencies used in the Xcode project.
 The actual dependency management is handled through Xcode's built-in Swift Package Manager integration.
 
 ### How to Add Dependencies in Xcode:
 
 1. Open the book-audio.xcodeproj file in Xcode
 2. Select the project in the navigator
 3. Go to Package Dependencies tab
 4. Click the "+" button to add packages
 5. Enter the repository URLs listed above
 6. Select appropriate version requirements
 7. Add to the "book-audio" target
 
 ### Current Dependencies:
 
 #### ZIPFoundation (v0.9.0+)
 - **Purpose**: EPUB file extraction and parsing
 - **Usage**: EPUBParser service for reading ZIP-based EPUB files
 - **Import**: `import ZIPFoundation`
 
 #### OpenAI SDK (v0.2.0+)
 - **Purpose**: Advanced text-to-speech and AI integration
 - **Usage**: TTSManager for high-quality voice synthesis
 - **Import**: `import OpenAI`
 
 ### Platform Requirements:
 - iOS 15.0 or later
 - Swift 5.9 or later
 - Xcode 15.0 or later
 
 ### Build Configuration:
 - Debug: All dependencies included for development
 - Release: Optimized builds with proper dependency linking
 
 ### Troubleshooting:
 - If build fails, clean build folder (Cmd+Shift+K)
 - Reset package caches if needed: File → Package Dependencies → Reset Package Caches
 - Ensure proper import statements in source files
 - Verify target membership for all Swift files
 
 ### Security Notes:
 - OpenAI API keys should be stored securely (Keychain)
 - Never commit API keys to version control
 - Use environment variables for sensitive configuration
 */
