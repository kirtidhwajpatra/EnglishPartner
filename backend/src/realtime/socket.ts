import { Server } from 'socket.io';
import { createAdapter } from '@socket.io/redis-adapter';
import { Server as HttpServer } from 'http';
import redis from '../config/redis';
import { env } from '../config/env';
import { socketAuthMiddleware } from './socket.auth';
import { userEvents } from './socket.events';

export const initSocket = (httpServer: HttpServer) => {
    const io = new Server(httpServer, {
        cors: {
            origin: '*', // Configure appropriately for production
            methods: ['GET', 'POST'],
        },
        // Adding a ping interval to keep connections alive and detect disconnects
        pingInterval: 10000,
        pingTimeout: 5000,
    });

    // Redis Adapter for scaling
    // We need a subClient for subscriber
    const pubClient = redis;
    const subClient = redis.duplicate();

    io.adapter(createAdapter(pubClient, subClient));

    // Middleware
    io.use(socketAuthMiddleware);

    // Events
    userEvents(io);

    console.log('✅ Socket.IO Initialized');
    return io;
};
