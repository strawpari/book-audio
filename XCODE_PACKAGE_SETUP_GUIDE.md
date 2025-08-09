# 📦 Xcode Package Manager Setup Guide

## Step-by-Step Instructions to Add Swift Packages

### 🚀 Step 1: Open Your Project
```bash
open book-audio.xcodeproj
```

### 📋 Step 2: Navigate to Package Dependencies

1. **In Xcode Navigator Panel (left side):**
   - Click on the **book-audio** project file (blue icon at the top)
   - This will open the project settings in the main editor

2. **In the Project Editor:**
   - You'll see tabs like "General", "Build Settings", etc.
   - Click on the **"Package Dependencies"** tab
   - This shows all current Swift packages (should be empty initially)

### ➕ Step 3: Add ZIPFoundation Package

1. **Click the "+" button** (bottom left of the Package Dependencies section)

2. **In the "Add Package Dependency" dialog:**
   - **Enter URL:** `https://github.com/weichsel/ZIPFoundation.git`
   - **Press Enter** or click "Add Package"

3. **Configure Package Options:**
   - **Dependency Rule:** "Up to Next Major Version"
   - **Version:** Should show "0.9.0" (or latest)
   - **Click "Add Package"**

4. **Choose Package Product:**
   - You'll see "ZIPFoundation" as an option
   - **Select:** ✅ ZIPFoundation
   - **Add to Target:** ✅ book-audio
   - **Click "Add Package"**

### 🤖 Step 4: Add OpenAI Swift SDK

1. **Click the "+" button again**

2. **In the "Add Package Dependency" dialog:**
   - **Enter URL:** `https://github.com/MacPaw/OpenAI.git`
   - **Press Enter** or click "Add Package"

3. **Configure Package Options:**
   - **Dependency Rule:** "Up to Next Major Version"
   - **Version:** Should show "0.2.0" (or latest)
   - **Click "Add Package"**

4. **Choose Package Product:**
   - You'll see "OpenAI" as an option
   - **Select:** ✅ OpenAI
   - **Add to Target:** ✅ book-audio
   - **Click "Add Package"**

### ✅ Step 5: Verify Installation

After adding both packages, you should see:

**In Package Dependencies tab:**
```
📦 ZIPFoundation  0.9.0 (or latest)
📦 OpenAI         0.2.0 (or latest)
```

**In Navigator Panel (left side):**
- Under "Package Dependencies" folder
- You should see both ZIPFoundation and OpenAI listed

### 🔨 Step 6: Test Build

1. **Select a Simulator:** 
   - In the top toolbar, choose "iPhone 15" or "iPhone 16" simulator

2. **Build the project:**
   - Press **Cmd+B** (or Product → Build)
   - Should build successfully now

3. **Run the app:**
   - Press **Cmd+R** (or Product → Run)
   - App should launch in simulator

## 🚨 Troubleshooting

### If Package Addition Fails:

**Network Issues:**
- Check internet connection
- Try again in a few minutes

**Repository Access:**
- Verify URLs are correct:
  - `https://github.com/weichsel/ZIPFoundation.git`
  - `https://github.com/MacPaw/OpenAI.git`

**Xcode Issues:**
- **File → Package Dependencies → Reset Package Caches**
- **Clean Build Folder:** Cmd+Shift+K
- **Restart Xcode** if needed

### If Build Fails After Adding Packages:

1. **Clean Build:** Cmd+Shift+K
2. **Reset Package Caches:** File → Package Dependencies → Reset Package Caches  
3. **Build Again:** Cmd+B

### Version Conflicts:
- If you get version conflicts, try:
  - "Up to Next Major Version" for both packages
  - Or manually select compatible versions

## 📱 Expected Results

**After Successful Setup:**
- ✅ Both packages appear in Package Dependencies
- ✅ Project builds without errors
- ✅ Import statements work in service files
- ✅ App runs in simulator
- ✅ Console shows package availability messages

**Console Output Should Show:**
```
📦 ZIPFoundation available - full EPUB parsing enabled
🤖 OpenAI client ready for advanced TTS
```

## 🎯 Alternative: Command Line (Advanced)

If GUI doesn't work, you can try:
```bash
# Navigate to project
cd /Users/parigabriel/Documents/Repos/personal/book-audio

# This may work with newer Xcode versions
xcodebuild -resolvePackageDependencies -project book-audio.xcodeproj
```

## 🔄 Next Steps

Once packages are added:
1. Build and test the app
2. Check that both services show package availability
3. Try the EPUB parsing functionality
4. Configure OpenAI API key for TTS (optional)

The app is designed to work with fallback implementations, so even if packages aren't added, it will still run with basic functionality.
