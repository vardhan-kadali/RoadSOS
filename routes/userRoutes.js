const express = require('express');
const router = express.Router();
const { getProfile } = require('../controllers/userController');
const { protect } = require('../middleware/authMiddleware');

// Get current user profile (requires auth token)
router.get('/profile', protect, getProfile);

module.exports = router;
