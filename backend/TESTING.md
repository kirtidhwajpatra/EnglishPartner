# Testing Guide - English Ji Backend

Follow these steps to verify that your backend, database, Redis, and Realtime features are working correctly.

## 1. Prerequisites

Ensure you have the following running:
- **PostgreSQL**: Database server.
- **Redis**: Key-value store (`redis-server`).
- **Backend**: The Node.js server.

Ensure your `.env` file has:
```env
DATABASE_URL="postgresql://..."
REDIS_URL="redis://localhost:6379"
GOOGLE_APPLICATION_CREDENTIALS="./path-to-key.json"
```

## 2. Start the Server

Open a terminal in the `backend` directory and run:

```bash
npm run dev
```

You should see:
- `✅ Firebase Admin Initialized`
- `✅ Redis Connected`
- `✅ Socket.IO Initialized`
- `🚀 Server running...`

## 3. Automated Verification Script

We have provided a script to automatically check Health, APIs, and Socket connection.

**Run the script:**
```bash
npx ts-node scripts/verify_integration.ts
```

1.  **Health Check**: It will ping the server to see if it's reachable.
2.  **Auth Token**: It will ask for a Firebase ID Token.
    - *If you don't have one*: Press Enter to skip (verifies health only).
    - *If you have one*: Paste it to test the `/api/users/me` endpoint and Socket connection.

## 4. Manual Testing

### A. Health Check
```bash
curl http://localhost:3000/health
# Expected: {"status":"ok",...}
```

### B. Socket.IO Presence Test
1.  Open two terminal tabs.
2.  In Tab 1, run the verification script with a valid token.
3.  In Tab 2, run it again with a **different** user token (if possible) or the same one.
4.  You should see `user:online` and `discover:update` events in the logs when the second client connects.

### C. Discovery Cache
1.  Request the discover feed:
    ```bash
    curl -H "Authorization: Bearer YOUR_TOKEN" http://localhost:3000/api/users/discover
    ```
    - First request: Hits Database (slower, caches result).
    - Second request: Hits Redis (faster).
2.  Update your profile (e.g., change bio via Postman/curl).
    - This should invalidate the cache.
3.  Request discover feed again -> Hits Database (fresh data).

## 5. Troubleshooting

- **Redis Connection Error**: Ensure `redis-server` is running.
- **Socket Auth Error**: Your Firebase Token might be expired. Refresh it in your app.
- **Prisma Error**: Run `npx prisma migrate dev` to ensure DB is up to date.
