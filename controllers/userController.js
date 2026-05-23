// @desc    Get user profile
// @route   GET /api/user/profile
// @access  Private
const getProfile = async (req, res, next) => {
  try {
    // req.user has already been set by the authMiddleware (protect)
    // and the password field has been excluded.
    if (!req.user) {
      res.status(404);
      throw new Error('User not found');
    }

    res.json({
      success: true,
      message: 'Profile retrieved successfully',
      user: {
        id: req.user._id,
        name: req.user.name,
        email: req.user.email,
        phone: req.user.phone,
        emergencyContacts: req.user.emergencyContacts,
        createdAt: req.user.createdAt,
      },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getProfile,
};
