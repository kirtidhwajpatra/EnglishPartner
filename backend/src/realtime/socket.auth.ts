import { Socket } from 'socket.io';
import { firebaseAuth } from '../config/firebase';

export interface AuthenticatedSocket extends Socket {
    user?: {
        uid: string;
        email?: string;
    };
}

export const socketAuthMiddleware = async (socket: Socket, next: (err?: Error) => void) => {
    const token = socket.handshake.auth.token;

    if (!token) {
        return next(new Error('Authentication error: Token missing'));
    }

    try {
        const decodedToken = await firebaseAuth.verifyIdToken(token);
        (socket as AuthenticatedSocket).user = {
            uid: decodedToken.uid,
            email: decodedToken.email,
        };
        next();
    } catch (error) {
        console.error('Socket Auth Error:', error);
        next(new Error('Authentication error: Invalid token'));
    }
};
