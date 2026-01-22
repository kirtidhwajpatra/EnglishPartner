import Redis from 'ioredis';
import { env } from './env';

const redis = new Redis(env.REDIS_URL, {
    maxRetriesPerRequest: null, // Required for some libraries, good practice
    retryStrategy(times) {
        const delay = Math.min(times * 50, 2000);
        return delay;
    },
});

redis.on('connect', () => {
    console.log('✅ Redis Connected');
});

redis.on('error', (err) => {
    console.error('❌ Redis Connection Error:', err);
});

export default redis;
