const express = require('express');
const router = express.Router();
const { triggerEmergency } = require('../controllers/emergencyController');
const { protect } = require('../middleware/authMiddleware');

// Trigger emergency alert log (requires auth token)
router.post('/', protect, triggerEmergency);

module.exports = router;
