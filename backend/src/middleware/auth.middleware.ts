import { Request, Response, NextFunction } from 'express';
import { firebaseAuth } from '../config/firebase';

// Extend Express Request to include user property
declare global {
    namespace Express {
        interface Request {
            user?: {
                uid: string;
                email?: string;
            };
        }
    }
}

export const authenticateUser = async (req: Request, res: Response, next: NextFunction) => {
    const authHeader = req.headers.authorization;

    if (!authHeader || !authHeader.startsWith('Bearer ')) {
        return res.status(401).json({ error: 'Unauthorized: No token provided' });
    }

    const token = authHeader.split('Bearer ')[1];

    try {
        console.log('🔑 Verifying Firebase token...');
        const decodedToken = await firebaseAuth.verifyIdToken(token);
        console.log('✅ Token verified for user:', decodedToken.uid, decodedToken.email);
        req.user = {
            uid: decodedToken.uid,
            email: decodedToken.email,
        };
        next();
    } catch (error: any) {
        console.error('❌ Firebase token verification failed:');
        console.error('Error code:', error.code);
        console.error('Error message:', error.message);
        console.error('Token preview:', token.substring(0, 50) + '...');
        return res.status(403).json({ error: 'Unauthorized: Invalid token' });
    }
};
