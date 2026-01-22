import http from 'http';
import app from './app';
import { env } from './config/env';
import { initSocket } from './realtime/socket';

const PORT = env.PORT;

const server = http.createServer(app);
const io = initSocket(server);

server.listen(PORT, () => {
    console.log(`
🚀 Server running in ${env.NODE_ENV} mode
⭐ Port: ${PORT}
  `);
});

// Handle unhandled promise rejections
process.on('unhandledRejection', (err: Error) => {
    console.log('UNHANDLED REJECTION! 💥 Shutting down...');
    console.log(err.name, err.message);
    server.close(() => {
        process.exit(1);
    });
});
