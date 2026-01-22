# 🧪 Testing Guide - What Changed & How to Test

## What's Different Now?

### Before (Mock Data)
- ❌ Discover showed fake/hardcoded users
- ❌ No real user profiles stored anywhere
- ❌ No online/offline status tracking
- ❌ Profile changes weren't saved
- ❌ Everything was local to your device

### After (Real Backend)
- ✅ **Real User Profiles**: Stored in PostgreSQL database
- ✅ **Live Discover Feed**: Shows actual users from database (cached in Redis)
- ✅ **Realtime Presence**: See who's online/offline instantly
- ✅ **Persistent Data**: Profile edits save to database
- ✅ **Multi-Device Sync**: Changes appear on all devices immediately

---

## 🎯 What to Test

### Test 1: App Launch & Connection (30 seconds)

**What happens:**
- App connects to backend automatically
- Your presence is marked as "online" in database
- Socket establishes realtime connection

**How to test:**
1. Run app in Simulator (Cmd+R)
2. Open Xcode Console (Cmd+Shift+Y)
3. Look for these logs:

```
✅ Socket Connected
🔌 User connected: <your-firebase-uid>
📡 API Response [GET /users/me]: {...}
```

**What to check in backend terminal:**
```
🔌 User connected: <firebase-uid> (<socket-id>)
✅ Message sent to Cloud: <message-id>
```

---

### Test 2: User Profile Creation (1 minute)

**What happens:**
- First time you login → Backend creates your profile
- Profile stored in PostgreSQL with your Firebase UID

**How to test:**
1. Login with Firebase (if not already)
2. Check console for: `📡 API Response [POST /users]`
3. Verify in backend terminal: `✅ User created: <username>`

**Verify in database:**
```bash
# In backend terminal
psql -U postgres -d englishji -c "SELECT username, is_online FROM \"User\";"
```
You should see your user with `is_online = true`

---

### Test 3: Discover Feed (Real Users) (1 minute)

**What happens:**
- Discover screen fetches real users from backend
- First load: Hits database (slower)
- Second load: Hits Redis cache (instant)

**How to test:**
1. Navigate to Discover screen
2. Check console for: `✅ Fetched X users from backend`
3. Check backend logs for: `Cache Miss` → DB query
4. Close and reopen Discover
5. Backend should show: `Cache Hit` (faster response)

**What you'll see:**
- Real users from your database (initially might be just you)
- Online status indicators (green dot if online)

---

### Test 4: Realtime Presence (2 minutes)

**What happens:**
- When you open app → Everyone sees you come online
- When you close app → Everyone sees you go offline
- Updates happen instantly via Socket.IO

**How to test:**
1. Run app on **Simulator 1** (iPhone 15 Pro)
2. Run app on **Simulator 2** (iPhone 14)
   - Xcode → Product → Destination → Add Additional Simulators
3. Watch both consoles for:

```
Simulator 1: 🟢 User Online: { firebase_uid: "..." }
Simulator 2: ✅ Socket Connected
```

4. Close Simulator 2
5. Simulator 1 should show: `⚫ User Offline: { firebase_uid: "..." }`

---

### Test 5: Profile Updates (1 minute)

**What happens:**
- Edit your profile → Saves to database
- Discover cache invalidates
- All connected clients get `discover:update` event

**How to test:**
1. Go to "My Profile" → Edit
2. Change your bio or name
3. Save changes
4. Check console: `📡 API Response [PATCH /users/me]`
5. Backend logs: `Invalidating discover cache`
6. All other devices receive: `✨ Discover Update Signal Received`

---

### Test 6: Redis Caching Performance (1 minute)

**What happens:**
- Discover feed cached for 60 seconds
- Dramatically faster on subsequent loads

**How to test:**
1. Open Discover → Note the time in backend logs
2. Close and reopen immediately
3. Compare response times:
   - First load: ~100-200ms (database query)
   - Cached load: ~5-10ms (Redis)

**Backend logs to watch:**
```
First load:  "Fetching from DB..."
Second load: "Cache Hit - Returning from Redis"
```

---

## 🔍 Where to Look for Changes

### In Your App (Visible Changes)
- **Discover Screen**: Shows real users (not mock data)
- **Online Status**: Green dots for online users
- **Profile Screen**: Edits actually save and persist

### In Xcode Console (Logs)
```
✅ Socket Connected
📡 API Response [GET /users/me]: {...}
🟢 User Online: {...}
✨ Discover Update Signal Received
```

### In Backend Terminal (Server Logs)
```
🔌 User connected: <uid>
✅ Redis Connected
Cache Hit/Miss indicators
DB queries
```

---

## 🐛 Common Issues & Solutions

| Issue | Cause | Solution |
|-------|-------|----------|
| "Socket not connected" | Backend not running | Check `npm run dev` is running |
| "No users in Discover" | Empty database | Create test users or login with multiple accounts |
| "Auth error" | Firebase token expired | Logout and login again |
| "Connection refused" | Wrong URL | Ensure using `localhost:3000` for Simulator |

---

## 🎉 Success Indicators

You'll know everything is working when:

1. ✅ Console shows `✅ Socket Connected`
2. ✅ Backend shows your user connected
3. ✅ Discover loads real users (even if just you)
4. ✅ Profile edits save and persist
5. ✅ Opening second simulator triggers presence events
6. ✅ Redis cache makes Discover instant on reload

---

## 📊 Quick Performance Check

**Before (Mock Data):**
- Discover load: Instant (but fake data)
- Profile save: Lost on app restart
- Multi-device: Not synced

**After (Real Backend):**
- Discover first load: ~100ms (database)
- Discover cached: ~5ms (Redis)
- Profile save: Persisted forever
- Multi-device: Synced in realtime

---

## Next Steps After Testing

Once everything works:
1. Create test users (multiple Firebase accounts)
2. Test chat functionality (if implemented)
3. Deploy backend to production (Railway/Render)
4. Update iOS app URLs to production endpoint
5. Test on real device (not just Simulator)

**You're now running a production-grade backend!** 🚀
