# 🚀 Pre-Flight Checklist - English Ji

## ✅ Backend Status (All Systems Go)

### Services Running
- [x] **Node.js Server**: Running on `localhost:3000` ✅
- [x] **Redis**: Connected and responding (PONG) ✅
- [x] **PostgreSQL**: Database `englishji` migrated ✅
- [x] **Socket.IO**: Initialized with Redis adapter ✅

### API Endpoints Verified
- [x] `GET /health` → `{"status":"ok"}` ✅
- [x] `POST /api/users` → Ready
- [x] `GET /api/users/me` → Ready
- [x] `PATCH /api/users/me` → Ready
- [x] `GET /api/users/discover` → Ready (Redis cached)

### Realtime Events Ready
- [x] `user:online` → Broadcasts when user connects
- [x] `user:offline` → Broadcasts when user disconnects
- [x] `discover:update` → Signals feed refresh needed

---

## ⚠️ iOS Setup Required (5 Minutes)

### Files Created ✅
- [x] `Managers/APIService.swift` (4.5 KB) - Present in filesystem
- [x] `Managers/SocketManager.swift` (3.4 KB) - Present in filesystem
- [x] `IOS_INTEGRATION.md` - Setup guide created

### Action Items for You

#### 1. Install Socket.IO Package (2 min)
```
1. Open EnglishJi.xcodeproj in Xcode
2. File → Add Package Dependencies
3. Paste: https://github.com/socketio/socket.io-client-swift
4. Version: 16.0.0 or later
5. Click "Add Package"
```

#### 2. Add Files to Xcode Project (1 min)
```
1. In Xcode, right-click "Managers" folder
2. Select "Add Files to EnglishJi..."
3. Navigate to Managers/ folder
4. Select:
   - APIService.swift
   - SocketManager.swift
5. UNCHECK "Copy items if needed"
6. Click "Add"
```

#### 3. Initialize Socket on Launch (2 min)
Open `EnglishJiApp.swift` and add:

```swift
import SwiftUI
import FirebaseCore

@main
struct EnglishJiApp: App {
    init() {
        FirebaseApp.configure()
        
        // 🔥 NEW: Connect to backend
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

---

## 🧪 Testing Scenarios

### Test 1: Basic Health Check
**Expected**: Backend responds instantly
```bash
curl http://localhost:3000/health
# Should return: {"status":"ok","timestamp":"..."}
```
**Status**: ✅ PASSING

### Test 2: User Profile Creation
**Steps**:
1. Launch app in Simulator
2. Login with Firebase
3. Check Xcode console for: `📡 API Response [POST /users]`

**Expected**: User created in PostgreSQL

### Test 3: Realtime Presence
**Steps**:
1. Launch app → Check console for `✅ Socket Connected`
2. Open second simulator → Both should see `🟢 User Online` events
3. Close one → Other sees `⚫ User Offline`

**Expected**: Presence synced across all clients

### Test 4: Discover Feed (Redis Cache)
**Steps**:
1. Open Discover screen
2. Check backend logs for `Cache Miss` → DB query
3. Close and reopen Discover
4. Check backend logs for `Cache Hit` → Instant response

**Expected**: Second load is instant (served from Redis)

---

## 📋 Final Checklist

### Backend (Ready ✅)
- [x] Server running on port 3000
- [x] Database migrated and accessible
- [x] Redis caching active
- [x] Socket.IO configured
- [x] Firebase Admin initialized

### iOS (Needs 5 min setup ⚠️)
- [ ] Socket.IO package installed via SPM
- [ ] APIService.swift added to Xcode
- [ ] SocketManager.swift added to Xcode
- [ ] Socket initialized in EnglishJiApp.swift

### Environment (Ready ✅)
- [x] `.env` configured with DATABASE_URL
- [x] `.env` has GOOGLE_APPLICATION_CREDENTIALS
- [x] Firebase service account key present

---

## 🎯 You're Ready When...

1. ✅ Backend terminals show no errors
2. ✅ Socket.IO package installed in Xcode
3. ✅ New files added to Xcode project
4. ✅ Socket initialized on app launch
5. ✅ App builds successfully

**Then**: Run the app and check console for:
- `✅ Socket Connected`
- `📡 API Response [GET /users/me]`
- `✅ Fetched X users from backend`

---

## 🆘 Quick Troubleshooting

| Issue | Solution |
|-------|----------|
| "Cannot find SocketIO" | Install package via SPM, clean build |
| "Connection refused" | Ensure backend running on port 3000 |
| "Auth error" | Check Firebase credentials in backend `.env` |
| "No users in Discover" | Create test users via API or manually in DB |

---

**Estimated Setup Time**: 5 minutes
**Current Status**: Backend 100% ready, iOS needs package + 3 file additions
