const mongoose = require('mongoose');

/**
 * Establishes connection to MongoDB Atlas or local MongoDB
 */
const connectDB = async () => {
  try {
    const conn = await mongoose.connect(process.env.MONGODB_URI);
    
    console.log(`\x1b[32m%s\x1b[0m`, `✔ MongoDB Connected: ${conn.connection.host}`);
  } catch (error) {
    console.error(`\x1b[31m%s\x1b[0m`, `✖ MongoDB Connection Error: ${error.message}`);
    console.log(`\n\x1b[33m%s\x1b[0m`, `💡 Troubleshooting Tips:`);
    console.log(`1. Ensure your MongoDB Atlas connection string in .env is correct.`);
    console.log(`2. If using local MongoDB, verify that the service is running (e.g., net start MongoDB).`);
    console.log(`3. Check that your current IP address is whitelisted in your MongoDB Atlas Network Access settings.\n`);
    
    // In a production app we might do process.exit(1),
    // but for a hackathon we'll log it and let the server attempt to run so debugging is easier.
    console.log(`⚠️  Warning: Database offline. Database-dependent endpoints will fail, but the Express server is online.`);
  }
};

module.exports = connectDB;
