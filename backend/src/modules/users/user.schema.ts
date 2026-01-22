import { z } from 'zod';

export const CreateUserSchema = z.object({
    body: z.object({
        name: z.string().min(2, 'Name must be at least 2 characters'),
        username: z.string().min(3, 'Username must be at least 3 characters')
            .regex(/^[a-zA-Z0-9_]+$/, 'Username can only contain letters, numbers, and underscores'),
        // bio, profile_image_url etc are optional on creation often, but let's see requirements.
        // "Check if firebase_uid exists, If not → create user" - might just send minimum info initially?
        // User object lists many fields. Let's make some optional for initial creation if not gathered yet.
        email: z.string().email().optional(), // Firebase usually provides this but it's not in our DB schema specifically, maybe we don't store it or just in firebase? Schema didn't list email in DB.
    }),
});

export const UpdateUserSchema = z.object({
    body: z.object({
        name: z.string().min(2).optional(),
        bio: z.string().max(300).optional(),
        language_level: z.string().optional(),
        interests: z.array(z.string()).optional(),
        profile_image_url: z.string().url().optional(),
    }),
});
