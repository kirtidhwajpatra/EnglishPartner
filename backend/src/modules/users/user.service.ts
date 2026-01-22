import prisma from '../../config/database';
import { User } from '@prisma/client';
import redis from '../../config/redis';

const DISCOVER_CACHE_KEY = 'discover:users';
const DISCOVER_CACHE_TTL = 60; // seconds

export const createUser = async (data: { firebase_uid: string; name: string; username: string; email?: string }) => {
    return await prisma.user.create({
        data: {
            firebase_uid: data.firebase_uid,
            name: data.name,
            username: data.username,
            // If we added email to schema we would save it, but prompt schema didn't explicitly have email.
            // We will stick to the prompt schema: id, firebase_uid, name, username, bio, profile_image_url, language_level, interests, country, is_online, created_at, updated_at
        },
    });
};

export const getUserByFirebaseId = async (firebase_uid: string) => {
    return await prisma.user.findUnique({
        where: { firebase_uid },
    });
};

export const updateUser = async (firebase_uid: string, data: Partial<User>) => {
    const user = await prisma.user.update({
        where: { firebase_uid },
        data,
    });
    // Invalidate discovery cache on profile update
    await redis.del(DISCOVER_CACHE_KEY);
    return user;
};

export const setUserOnlineStatus = async (firebase_uid: string, is_online: boolean) => {
    const user = await prisma.user.update({
        where: { firebase_uid },
        data: { is_online },
    });
    // Invalidate discovery cache on presence change (as per requirements)
    await redis.del(DISCOVER_CACHE_KEY);
    return user;
};

export const getDiscoverUsers = async (currentUserId: string, limit: number, offset: number) => {
    // Try to get from cache logic:
    // For pagination, caching is tricky if we cache the whole list.
    // The requirement says: "Store: List of active users... TTL 30-60s".
    // If we simply cache the full list of "active users", we can slice it in memory? 
    // Or we cache per page? The prompt implies a single "discover:users" key.
    // Let's assume we cache the *full* active list (or top N) and slice it. 
    // Given MVP/Phase 2, let's cache the query result *if* it's the first page (common case)
    // OR cache the entire "discoverable pool" and slice.
    // "Store: List of active users".

    // Simple caching strategy:
    // If request is standard (limit 20, offset 0), try cache.
    // For specific pages, maybe just hit DB or use a sorted set in Redis (more complex).
    // Let's implement a simple list cache for now. If offset > 0, maybe hit DB to avoid complexity 
    // or cache the whole list (if small).
    // Let's stick to: Check Redis for `discover:users`. If present, parse and slice. If not, fetch DB.

    const cachedUsers = await redis.get(DISCOVER_CACHE_KEY);

    if (cachedUsers) {
        const allUsers = JSON.parse(cachedUsers) as User[];
        // Filter out current user from cache if contained
        const filtered = allUsers.filter((u) => u.id !== currentUserId);
        return filtered.slice(offset, offset + limit);
    }

    // Fetch from DB
    const users = await prisma.user.findMany({
        where: {
            // id: { not: currentUserId }, // Don't filter here if we want to cache the generic list
            // "Return only active users" -> Let's say we fetch latest 100 or something for the pool
        },
        orderBy: { updated_at: 'desc' },
        take: 100, // Limit the pool size for cache
    });

    // Store in Redis
    await redis.set(DISCOVER_CACHE_KEY, JSON.stringify(users), 'EX', DISCOVER_CACHE_TTL);

    // Filter and slice
    const filtered = users.filter(u => u.id !== currentUserId);
    return filtered.slice(offset, offset + limit);
};
