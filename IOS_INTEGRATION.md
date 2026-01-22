# iOS Backend Integration Guide

## Overview
This guide will help you connect your English Ji iOS app to the local backend server.

## Prerequisites
✅ Backend server running (`npm run dev` in `backend/`)
✅ Redis running (`redis-server`)
✅ PostgreSQL configured and migrated

## Step 1: Install Socket.IO Client

Add the Socket.IO client library to your Xcode project:

1. Open `EnglishJi.xcodeproj` in Xcode
2. Go to **File → Add Package Dependencies**
3. Enter URL: `https://github.com/socketio/socket.io-client-swift`
4. Select version: **16.0.0** or later
5. Click **Add Package**

## Step 2: Add New Files to Xcode

The following files have been created in `Managers/`:
- `APIService.swift` - REST API communication
- `SocketManager.swift` - Realtime presence & events

**Add them to Xcode:**
1. Right-click on `Managers` folder in Xcode
2. Select **Add Files to "EnglishJi"...**
3. Navigate to `Managers/` and select both files
4. Ensure **"Copy items if needed"** is unchecked (they're already in the folder)
5. Click **Add**

## Step 3: Initialize Services on App Launch

Update `EnglishJiApp.swift`:

```swift
import SwiftUI
import FirebaseCore

@main
struct EnglishJiApp: App {
    init() {
        FirebaseApp.configure()
        
        // Connect to backend socket after Firebase auth
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            SocketManager.shared.connect()
        }
    }
    
    var body: some Scene {
        WindowGroup {
            MainAppView()
        }
    }
}
```

## Step 4: Update Discover View (Optional Enhancement)

To fetch real users from the backend instead of mock data, you can update `DiscoverPeopleView.swift`:

```swift
// Add at the top of the view
@State private var backendUsers: [UserBackendModel] = []

// Add in onAppear:
.onAppear {
    fetchRealUsers()
    
    // Listen for realtime updates
    NotificationCenter.default.addObserver(
        forName: .discoverUpdateNeeded,
        object: nil,
        queue: .main
    ) { _ in
        fetchRealUsers()
    }
}

// Add this function:
private func fetchRealUsers() {
    APIService.shared.getDiscoverUsers { result in
        switch result {
        case .success(let response):
            DispatchQueue.main.async {
                self.backendUsers = response.data
                print("✅ Fetched \(response.data.count) users from backend")
            }
        case .failure(let error):
            print("❌ Discover fetch failed: \(error)")
        }
    }
}
```

## Step 5: Test the Integration

### A. Test REST API
1. Run the app in Simulator
2. Login with Firebase
3. Check Xcode console for:
   - `📡 API Response [GET /users/me]: {...}`
   - `✅ Fetched X users from backend`

### B. Test Realtime Presence
1. Check console for:
   - `✅ Socket Connected`
   - `🟢 User Online: {...}`
2. Open another simulator/device
3. You should see presence events in both consoles

### C. Test Discover Cache
1. Open Discover screen → Check backend logs for DB query
2. Close and reopen → Should see "Cache Hit" in backend logs (faster)
3. Update your profile → Cache invalidates, next fetch hits DB

## Troubleshooting

### "Cannot find 'SocketIO' in scope"
- Ensure Socket.IO package is added via SPM
- Clean build folder: **Product → Clean Build Folder**
- Restart Xcode

### "Connection refused" or timeout
- Ensure backend is running on port 3000
- For **real device**, change `localhost` to your Mac's IP:
  - Find IP: `ifconfig | grep inet`
  - Update `APIService.swift` and `SocketManager.swift` URLs

### Socket auth fails
- Check Firebase token is valid
- Verify `GOOGLE_APPLICATION_CREDENTIALS` in backend `.env`
- Check backend logs for auth errors

## Network Configuration for Device Testing

If testing on a real iPhone (not Simulator):

1. Find your Mac's local IP:
   ```bash
   ifconfig | grep "inet " | grep -v 127.0.0.1
   ```

2. Update in `APIService.swift`:
   ```swift
   private let baseURL = "http://YOUR_MAC_IP:3000/api"
   ```

3. Update in `SocketManager.swift`:
   ```swift
   self.manager = SocketManagerSpec(socketURL: URL(string: "http://YOUR_MAC_IP:3000")!, config: config)
   ```

4. Ensure both devices are on the same WiFi network

## What's Working Now

✅ **User Authentication**: Firebase tokens verified by backend
✅ **User Profiles**: Create, Read, Update via REST API
✅ **Discover Feed**: Cached in Redis, auto-refreshes on updates
✅ **Realtime Presence**: Online/offline status tracked and broadcasted
✅ **Scalable Architecture**: Ready for horizontal scaling with Redis adapter

## Next Steps

- Implement profile image upload (S3/Firebase Storage)
- Add chat messaging (Phase 3)
- Deploy to production (AWS/Railway/Render)
