# 🔍 Connection Diagnostic

## What I See in Your Console

✅ **App Built Successfully**
✅ **App Running**
⚠️ **Connection Issues**: Socket trying to connect but timing out

## Quick Checks (30 seconds each)

### Check 1: Is Backend Running?
Open Terminal and run:
```bash
curl http://localhost:3000/health
```

**Expected:** `{"status":"ok","timestamp":"..."}`
**If fails:** Backend isn't running - check your `npm run dev` terminal

---

### Check 2: Is Firebase Auth Working?
Look in your Xcode console for:
```
✅ Firebase Auth initialized
Current user: <uid>
```

**If you see "No User logged in":**
- You need to login with Firebase first
- Socket won't connect without authentication

---

### Check 3: Check Backend Logs
Look at your `npm run dev` terminal window.

**You should see:**
```
✅ Firebase Admin Initialized
✅ Redis Connected
✅ Socket.IO Initialized
🚀 Server running in development mode
⭐ Port: 3000
```

**If you see errors:** Backend didn't start properly

---

## Most Likely Issue: Not Logged In

The socket connection requires Firebase authentication. 

**Solution:**
1. In your app, make sure you're logged in with Firebase
2. Check console for: `Auth.auth().currentUser` is not nil
3. Socket will auto-connect 2 seconds after login

---

## Debug Steps

### Step 1: Add Debug Logging
The app should already log this, but verify you see:

```swift
// In console when app launches:
"🔥 Attempting socket connection..."
"✅ Socket Connected" // Success
// OR
"❌ Socket: No User logged in" // Need to login first
```

### Step 2: Manual Test
Try this in your app's `onAppear` somewhere:

```swift
.onAppear {
    print("🔍 Current User: \(Auth.auth().currentUser?.uid ?? "NOT LOGGED IN")")
    print("🔍 Backend URL: http://localhost:3000")
}
```

### Step 3: Test Backend Directly
In Terminal:
```bash
# Test if backend is reachable
curl -v http://localhost:3000/health

# Should return immediately with 200 OK
```

---

## Expected Flow

1. **App Launches** → Firebase initializes
2. **User Logs In** → Firebase auth completes
3. **2 Seconds Later** → Socket tries to connect
4. **Socket Connects** → Backend verifies token
5. **Success** → `✅ Socket Connected` in console

---

## Quick Fix Checklist

- [ ] Backend running on port 3000
- [ ] Redis running
- [ ] Firebase user logged in
- [ ] No firewall blocking localhost:3000
- [ ] Using Simulator (not real device with localhost)

---

## What to Look For

**In Xcode Console:**
```
✅ Socket Connected
🔌 User connected: <uid>
```

**In Backend Terminal:**
```
🔌 User connected: <firebase-uid> (<socket-id>)
✅ Socket.IO Initialized
```

If you see both, everything is working! 🎉

---

## Still Not Working?

1. **Restart backend:** Stop `npm run dev`, then restart
2. **Clean build:** Xcode → Product → Clean Build Folder
3. **Restart Simulator:** Cmd+Q the simulator, then run again
4. **Check Firebase:** Make sure you're actually logged in

---

## Next: Once Connected

When you see `✅ Socket Connected`, try:
1. Navigate to Discover screen
2. Check for: `📡 API Response [GET /users/discover]`
3. Backend should show: `Cache Miss` → DB query

That means everything is working! 🚀
