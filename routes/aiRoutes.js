const express = require('express');
const router = express.Router();
const { processRiskScore, assistantChat } = require('../controllers/aiController');
const { protect } = require('../middleware/authMiddleware');

router.post('/risk-score', protect, processRiskScore);
router.post('/assistant', protect, assistantChat);

module.exports = router;
