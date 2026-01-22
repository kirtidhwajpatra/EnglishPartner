import * as admin from 'firebase-admin';
import { env } from './env';

// Initialize Firebase Admin
// It will automatically use GOOGLE_APPLICATION_CREDENTIALS environment variable
// if provided, otherwise it looks for default credentials.
if (!admin.apps.length) {
    try {
        admin.initializeApp({
            credential: admin.credential.applicationDefault(),
        });
        console.log('✅ Firebase Admin Initialized');
    } catch (error) {
        console.error('❌ Failed to initialize Firebase Admin:', error);
        // process.exit(1); // Optional: Exit if firebase is critical (it is)
    }
}

export const firebaseAuth = admin.auth();
export default admin;
