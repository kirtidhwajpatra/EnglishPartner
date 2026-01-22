# Firebase Authentication Fix

## Problem
Backend is rejecting Firebase tokens with "Unauthorized: Invalid token"

## Root Cause
Your iOS app uses Firebase project **`okayenglish-29620`**, but the backend's service account key doesn't match this project.

## Solution

### Step 1: Download Correct Service Account Key

1. Go to [Firebase Console](https://console.firebase.google.com/)
2. Select project: **okayenglish-29620**
3. Click ⚙️ (Settings) → **Project Settings**
4. Go to **Service Accounts** tab
5. Click **"Generate New Private Key"**
6. Click **"Generate Key"** in the dialog
7. Save the downloaded file as `service-account-key.json`

### Step 2: Place File in Backend

Move the downloaded file to:
```
/Users/uday/Desktop/EnglishJi/backend/service-account-key.json
```

### Step 3: Update .env

Open `backend/.env` and ensure this line exists:
```
GOOGLE_APPLICATION_CREDENTIALS="./service-account-key.json"
```

### Step 4: Restart Backend

1. Stop the current `npm run dev` (Ctrl+C)
2. Run again: `npm run dev`
3. You should see: `✅ Firebase Admin Initialized`

### Step 5: Test

1. Run your iOS app
2. Navigate to Discover
3. Check console for: `✅ Fetched 3 users from backend`
4. Check backend logs for: `✅ Token verified for user: <uid>`

## Verification

**Backend logs should show:**
```
🔑 Verifying Firebase token...
✅ Token verified for user: 6RfMgCcatrVygBxSzkA5xgvFZ3o2 kirtidhwajpatra@gmail.com
```

**If still failing, backend will show:**
```
❌ Firebase token verification failed:
Error code: auth/argument-error
Error message: <detailed error>
```

This will help us debug further if needed.
