import { Request, Response, NextFunction } from 'express';
import * as userService from './user.service';

export const createUserController = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const { name, username } = req.body;
        const firebase_uid = req.user!.uid; // Verified by auth middleware

        // Check if exists (idempotency check asked by prompt "Check if firebase_uid exists")
        const existingUser = await userService.getUserByFirebaseId(firebase_uid);
        if (existingUser) {
            return res.status(200).json(existingUser);
        }

        const newUser = await userService.createUser({
            firebase_uid,
            name,
            username,
        });

        res.status(201).json(newUser);
    } catch (error) {
        next(error);
    }
};

export const getMeController = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const firebase_uid = req.user!.uid;
        const user = await userService.getUserByFirebaseId(firebase_uid);
        if (!user) {
            return res.status(404).json({ error: 'User not found' });
        }
        res.json(user);
    } catch (error) {
        next(error);
    }
};

export const updateMeController = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const firebase_uid = req.user!.uid;
        const updates = req.body;

        // Prevent updating immutable fields if necessary, though schema validation should handle structure.

        const updatedUser = await userService.updateUser(firebase_uid, updates);
        res.json(updatedUser);
    } catch (error) {
        next(error);
    }
};

export const discoverUsersController = async (req: Request, res: Response, next: NextFunction) => {
    try {
        const firebase_uid = req.user!.uid;
        const currentUser = await userService.getUserByFirebaseId(firebase_uid);

        if (!currentUser) return res.status(404).json({ error: 'Current user not found' });

        const page = parseInt(req.query.page as string) || 1;
        const limit = parseInt(req.query.limit as string) || 20;
        const offset = (page - 1) * limit;

        const users = await userService.getDiscoverUsers(currentUser.id, limit, offset);

        res.json({
            data: users,
            meta: {
                page,
                limit,
                count: users.length
            }
        });
    } catch (error) {
        next(error);
    }
};
