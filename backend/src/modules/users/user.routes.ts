import { Router } from 'express';
import { authenticateUser } from '../../middleware/auth.middleware';
import * as userController from './user.controller';

import { CreateUserSchema, UpdateUserSchema } from './user.schema';

const router = Router();

// All routes here should be protected?
// "Every protected API must: Accept Firebase JWT token..."
// The prompt implies these are the main APIs. "POST /api/users - Triggered when a Firebase-authenticated user opens the app first time"
// So they are protected by firebase token.

import { Request, Response, NextFunction } from 'express';
import { ZodSchema } from 'zod';

const validateRequest = (schema: ZodSchema) => (req: Request, res: Response, next: NextFunction) => {
    try {
        schema.parse({
            body: req.body,
            query: req.query,
            params: req.params,
        });
        next();
    } catch (err: any) {
        return res.status(400).send(err.errors);
    }
};


router.post('/', authenticateUser, validateRequest(CreateUserSchema), userController.createUserController);
router.get('/me', authenticateUser, userController.getMeController);
router.patch('/me', authenticateUser, validateRequest(UpdateUserSchema), userController.updateMeController);
router.get('/discover', authenticateUser, userController.discoverUsersController);

export default router;
