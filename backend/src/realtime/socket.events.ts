import { Server, Socket } from 'socket.io';
import { AuthenticatedSocket } from './socket.auth';
import * as userService from '../modules/users/user.service';

export const userEvents = (io: Server) => {
    io.on('connection', async (socket: Socket) => {
        const authSocket = socket as AuthenticatedSocket;
        const uid = authSocket.user?.uid;

        if (!uid) {
            console.log('Socket connected without UID (should be blocked by auth middleware)');
            return;
        }

        console.log(`🔌 User connected: ${uid} (${socket.id})`);

        // 1. Mark user online in DB & Redis
        try {
            await userService.setUserOnlineStatus(uid, true);

            // 2. Broadcast user:online
            socket.broadcast.emit('user:online', { firebase_uid: uid });

            // 3. Emit discover:update
            // (Handled implicitly by setUserOnlineStatus invalidating cache, but we also want to tell clients to refresh)
            io.emit('discover:update', { timestamp: Date.now() });

        } catch (error) {
            console.error(`Error setting user online: ${uid}`, error);
        }

        // Join a room with their own UID for private messages later
        socket.join(uid);

        socket.on('disconnect', async () => {
            console.log(`🔌 User disconnected: ${uid}`);

            try {
                // 1. Mark user offline
                await userService.setUserOnlineStatus(uid, false);

                // 2. Broadcast user:offline
                socket.broadcast.emit('user:offline', { firebase_uid: uid });

                // 3. Emit discover:update
                io.emit('discover:update', { timestamp: Date.now() });

            } catch (error) {
                console.error(`Error setting user offline: ${uid}`, error);
            }
        });
    });
};
