const jwt = require('jsonwebtoken');
const User = require('../models/User');

/**
 * Generate a JWT token
 * @param {string} id - User ID
 * @returns {string} JWT Token
 */
const generateToken = (id) => {
  return jwt.sign({ id }, process.env.JWT_SECRET, {
    expiresIn: '30d', // Expires in 30 days
  });
};

// @desc    Register a new user
// @route   POST /api/signup
// @access  Public
const signup = async (req, res, next) => {
  try {
    const { name, email, phone, password, emergencyContacts } = req.body;

    // Basic body check before passing to mongoose to avoid raw validation dumps
    if (!name || !email || !phone || !password) {
      res.status(400);
      throw new Error('Please enter name, email, phone, and password fields');
    }

    if (!emergencyContacts || !Array.isArray(emergencyContacts) || emergencyContacts.length === 0) {
      res.status(400);
      throw new Error('Please provide at least one emergency contact with a name and phone number');
    }

    // Check if user already exists (custom check to be explicit, though mongoose unique index handles this too)
    const userExists = await User.findOne({ email });
    if (userExists) {
      res.status(400);
      throw new Error('User already exists with this email address');
    }

    // Create user object
    const user = await User.create({
      name,
      email,
      phone,
      password,
      emergencyContacts,
    });

    if (user) {
      res.status(201).json({
        success: true,
        message: 'Registration successful',
        token: generateToken(user._id),
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          emergencyContacts: user.emergencyContacts,
        },
      });
    } else {
      res.status(400);
      throw new Error('Invalid user data provided');
    }
  } catch (error) {
    next(error); // Passes to errorMiddleware
  }
};

// @desc    Authenticate user & get token
// @route   POST /api/login
// @access  Public
const login = async (req, res, next) => {
  try {
    const { email, password } = req.body;

    // Check inputs
    if (!email || !password) {
      res.status(400);
      throw new Error('Please provide both email and password');
    }

    // Find user by email
    const user = await User.findOne({ email });

    // Verify user and compare password
    if (user && (await user.comparePassword(password))) {
      res.json({
        success: true,
        message: 'Login successful',
        token: generateToken(user._id),
        user: {
          id: user._id,
          name: user.name,
          email: user.email,
          phone: user.phone,
          emergencyContacts: user.emergencyContacts,
        },
      });
    } else {
      res.status(401);
      throw new Error('Invalid email or password');
    }
  } catch (error) {
    next(error);
  }
};

module.exports = {
  signup,
  login,
};
