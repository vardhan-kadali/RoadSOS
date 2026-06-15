const express = require('express');
const cors = require('cors');
const dotenv = require('dotenv');
const connectDB = require('./config/db');
const { errorHandler, notFound } = require('./middleware/errorMiddleware');

// Import routes
const authRoutes = require('./routes/authRoutes');
const userRoutes = require('./routes/userRoutes');
const locationRoutes = require('./routes/locationRoutes');
const emergencyRoutes = require('./routes/emergencyRoutes');
const aiRoutes = require('./routes/aiRoutes');
const historyRoutes = require('./routes/historyRoutes');

// Load environment variables from .env file
dotenv.config();

// Establish connection to MongoDB Atlas / Local MongoDB
connectDB();

const app = express();

// Standard middleware
app.use(cors()); // Allow Cross-Origin Requests (essential for frontend integration)
app.use(express.json()); // Parses incoming json request payloads
app.use(express.urlencoded({ extended: true }));

// Root health check endpoint (beginner-friendly visual status check)
app.get('/', (req, res) => {
  res.json({
    status: 'online',
    project: 'RoadSOS Backend API',
    version: '1.0.0',
    timestamp: new Date()
  });
});

// Register routes mapping to requirements
// Requirements: POST /signup, POST /login, GET /user/profile, POST /location/update, POST /emergency
app.use('/', authRoutes);             // Matches POST /signup and POST /login
app.use('/user', userRoutes);         // Matches GET /user/profile
app.use('/location', locationRoutes); // Matches POST /location/update
app.use('/emergency', emergencyRoutes); // Matches POST /emergency (mapped from root route in file)
app.use('/ai', aiRoutes);
app.use('/history', historyRoutes);

// Optional: Duplicate mounts prefixed with '/api' for broad frontend compatibility
app.use('/api', authRoutes);
app.use('/api/user', userRoutes);
app.use('/api/location', locationRoutes);
app.use('/api/emergency', emergencyRoutes);
app.use('/api/ai', aiRoutes);
app.use('/api/history', historyRoutes);

// Error fallback middleware (404 and global exceptions)
app.use(notFound);
app.use(errorHandler);

const PORT = process.env.PORT || 5000;

const server = app.listen(PORT, () => {
  console.log(`\n\x1b[36m%s\x1b[0m`, `🚀 RoadSOS Server initialized on port ${PORT} in ${process.env.NODE_ENV} mode.`);
  console.log(`\x1b[35m%s\x1b[0m`, `🔗 Local URL: http://localhost:${PORT}`);
  console.log(`\x1b[32m%s\x1b[0m`, `✔ Status endpoints and APIs are ready for testing.\n`);
});

// Handle unhandled promise rejections (crash server gracefully in extreme conditions)
process.on('unhandledRejection', (err) => {
  console.error(`\x1b[31m%s\x1b[0m`, `Unhandled Rejection: ${err.message}`);
  server.close(() => process.exit(1));
});
