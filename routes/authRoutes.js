const express = require('express');
const router = express.Router();
const { signup, login } = require('../controllers/authController');

// Routes mapped to /api/auth or root (depending on integration)
// For exact compliance, we can map these in the router mounts
router.post('/signup', signup);
router.post('/login', login);

module.exports = router;
