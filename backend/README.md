# English Ji Backend

Phase 1 & 2 Backend for the English Ji iOS Application. Built with Node.js, TypeScript, Express, Prisma, PostgreSQL, Redis, and Socket.IO.

## Features

### REST API
- **User Management**: Create, Read, Update user profiles.
- **Discover**: Find other active users (Cached via Redis).
- **Security**: Validates inputs with Zod, Helmet for headers, CORS enabled.

### Realtime (Phase 2)
- **User Presence**: Tracks online/offline status in DB and broadcasts events.
- **Data Sync**: Emits `discover:update` when users update profiles or change status.
- **Architecture**: Socket.IO with Redis Adapter for horizontal scaling.

## Prerequisites

- Node.js (v18+)
- PostgreSQL
- Redis
- Firebase Service Account Key

## Setup

1.  **Clone & Install**
    ```bash
    cd backend
    npm install
    ```

2.  **Environment Variables**
    Copy `.env.example` to `.env` and fill in:
    ```bash
    cp .env.example .env
    ```
    - `DATABASE_URL`: PostgreSQL connection string.
    - `REDIS_URL`: Redis connection string (default: `redis://localhost:6379`).
    - `GOOGLE_APPLICATION_CREDENTIALS`: Path to Firebase key.

3.  **Database Migration**
    ```bash
    npx prisma migrate dev --name init
    ```

4.  **Run Locally**
    ```bash
    # Ensure Redis is running
    redis-server
    
    # Start Backend
    npm run dev
    ```

## API Endpoints

- `POST /api/users`: Create user (Auth required).
- `GET /api/users/me`: Get profile.
- `PATCH /api/users/me`: Update profile.
- `GET /api/users/discover`: Get other users (Cached).

## Socket Events

**Client -> Server**
- Handshake Auth: `{ token: "FIREBASE_ID_TOKEN" }`

**Server -> Client**
- `user:online`: `{ firebase_uid: string }`
- `user:offline`: `{ firebase_uid: string }`
- `discover:update`: `{ timestamp: number }` (Refetch discover feed)
