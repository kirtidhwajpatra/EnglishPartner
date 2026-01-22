import axios from 'axios';
import { io } from 'socket.io-client';
import dotenv from 'dotenv';
import readline from 'readline';

dotenv.config();

const API_URL = `http://localhost:${process.env.PORT || 3000}`;
const rl = readline.createInterface({
    input: process.stdin,
    output: process.stdout
});

const askQuestion = (query: string): Promise<string> => {
    return new Promise(resolve => rl.question(query, resolve));
};

async function main() {
    console.log('🚀 English Ji Backend Verification Script');
    console.log('========================================');

    // 1. Health Check
    try {
        console.log(`\n📡 Checking Health at ${API_URL}/health...`);
        const healthRes = await axios.get(`${API_URL}/health`);
        console.log('✅ Health Check Passed:', healthRes.data);
    } catch (error: any) {
        console.error('❌ Health Check Failed. Is the server running?');
        console.error('Error:', error.message);
        process.exit(1);
    }

    // 2. Auth & Realtime Check
    console.log('\n🔐 Authentication Required for further tests.');
    console.log('To test User APIs and Realtime Sockets, we need a valid Firebase ID Token.');
    console.log('You can get this from your iOS app logs or using a custom client script.');

    const token = await askQuestion('Enter Firebase ID Token (press Enter to skip): ');

    if (!token.trim()) {
        console.log('Skipping authenticated tests.');
        process.exit(0);
    }

    // 3. Test API: Get Profile
    try {
        console.log('\n👤 Fetching Profile (`GET /api/users/me`)...');
        const profileRes = await axios.get(`${API_URL}/api/users/me`, {
            headers: { Authorization: `Bearer ${token}` }
        });
        console.log('✅ Profile Fetched:', profileRes.data.username);
    } catch (error: any) {
        console.error('❌ Profile Fetch Failed:', error.response?.data || error.message);
        // Continue anyway to test socket? Maybe socket will fail too if token is bad.
    }

    // 4. Test Socket Connection
    console.log('\n🔌 Testing Socket.IO Connection...');
    const socket = io(API_URL, {
        auth: { token },
        reconnection: false
    });

    socket.on('connect', () => {
        console.log('✅ Socket Connected! ID:', socket.id);
        console.log('Waiting for presence events...');
    });

    socket.on('connect_error', (err) => {
        console.error('❌ Socket Connection Error:', err.message);
    });

    socket.on('user:online', (data) => {
        console.log('🔔 Event Received: user:online', data);
    });

    socket.on('discover:update', (data) => {
        console.log('🔔 Event Received: discover:update', data);
        console.log('✨ Realtime events are working!');
        socket.disconnect();
        rl.close();
    });

    // Wait a bit then exit if no events
    setTimeout(() => {
        if (socket.connected) {
            console.log('⏱️  Timeout reached. Closing socket.');
            socket.disconnect();
            rl.close();
        }
    }, 10000);
}

main();
