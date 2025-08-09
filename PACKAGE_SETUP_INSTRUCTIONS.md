# Swift Package Manager Setup Instructions

## 📦 Adding Dependencies to Xcode Project

Since Xcode Package Manager requires GUI interaction, follow these steps to add the dependencies:

### Step 1: Open Project in Xcode
```bash
open book-audio.xcodeproj
```

### Step 2: Add ZIPFoundation Package

1. **In Xcode:** Select the project file (book-audio) in the navigator
2. **Go to:** Package Dependencies tab
3. **Click:** The "+" button
4. **Enter URL:** `https://github.com/weichsel/ZIPFoundation.git`
5. **Version:** "Up to Next Major" starting from 0.9.0
6. **Add to Target:** book-audio
7. **Click:** Add Package

### Step 3: Add OpenAI Swift SDK

1. **Click:** The "+" button again
2. **Enter URL:** `https://github.com/MacPaw/OpenAI.git`
3. **Version:** "Up to Next Major" starting from 0.2.0
4. **Add to Target:** book-audio
5. **Click:** Add Package

### Step 4: Verify Installation

After adding both packages, you should see them listed in:
- **Project Navigator:** Package Dependencies section
- **Package Dependencies Tab:** Both packages with version info

## 🔧 Alternative: Command Line Method

If you prefer command line (requires Xcode 14+):

```bash
# Navigate to project directory
cd /Users/parigabriel/Documents/Repos/personal/book-audio

# Add packages via xcodebuild (may not work with all Xcode versions)
xcodebuild -resolvePackageDependencies
```

## ✅ Verification Steps

1. **Build the project:** Cmd+B in Xcode
2. **Check imports:** Verify no import errors in updated service files
3. **Run in simulator:** Ensure app launches successfully

## 🚨 Troubleshooting

### If Package Addition Fails:
1. **Check internet connection**
2. **Verify repository URLs are accessible**
3. **Try "File → Package Dependencies → Reset Package Caches"**
4. **Restart Xcode if needed**

### If Build Fails After Adding Packages:
1. **Clean build folder:** Cmd+Shift+K
2. **Reset package caches:** File → Package Dependencies → Reset Package Caches
3. **Check import statements in service files**
4. **Verify target membership for all Swift files**

## 📱 Expected Results

After successful setup:
- ZIPFoundation available for EPUB parsing
- OpenAI SDK available for advanced TTS
- All service files updated with proper imports
- Project builds and runs without errors

## 🔄 Next Steps

Once packages are added in Xcode, the service files have already been updated with:
- Proper import statements
- Placeholder integration code
- Error handling for missing dependencies
- API usage examples

Continue with implementing the actual EPUB parsing and TTS functionality!
