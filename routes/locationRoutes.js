const express = require('express');
const router = express.Router();
const { updateLocation } = require('../controllers/locationController');
const { protect } = require('../middleware/authMiddleware');

// Update/log location coordinate (requires auth token)
router.post('/update', protect, updateLocation);

module.exports = router;
