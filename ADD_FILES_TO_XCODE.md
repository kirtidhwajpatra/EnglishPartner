# Adding Files to Xcode - Quick Guide

## Step 1: Locate the Files in Finder

The files are already in the correct location:
- `/Users/uday/Desktop/EnglishJi/Managers/APIService.swift`
- `/Users/uday/Desktop/EnglishJi/Managers/SocketManager.swift`

## Step 2: Add to Xcode (30 seconds)

### Method 1: Drag & Drop (Easiest)
1. Open **Finder** and navigate to: `/Users/uday/Desktop/EnglishJi/Managers/`
2. Open **Xcode** with your project
3. In Xcode's left sidebar, locate the **"Managers"** folder
4. **Drag** `APIService.swift` and `SocketManager.swift` from Finder into the Managers folder in Xcode
5. In the dialog that appears:
   - ✅ Check "Add to targets: EnglishJi"
   - ❌ **UNCHECK** "Copy items if needed" (files are already in the right place)
   - Click **"Finish"**

### Method 2: Right-Click (Alternative)
1. In Xcode, **right-click** on the "Managers" folder
2. Select **"Add Files to 'EnglishJi'..."**
3. Navigate to `/Users/uday/Desktop/EnglishJi/Managers/`
4. Select both:
   - `APIService.swift`
   - `SocketManager.swift`
5. **UNCHECK** "Copy items if needed"
6. Click **"Add"**

## Verification

After adding, you should see both files in Xcode's Managers folder with a blue icon (not gray).

## What's Already Done ✅

- ✅ Socket.IO package installed
- ✅ `EnglishJiApp.swift` updated with socket initialization
- ✅ Backend running and ready

## Next: Build & Run

1. Select a simulator (iPhone 15 Pro recommended)
2. Press **Cmd + B** to build
3. If build succeeds, press **Cmd + R** to run
4. Check Xcode console for:
   - `✅ Socket Connected`
   - `📡 API Response [GET /users/me]`

That's it! Your app will now connect to the backend.
