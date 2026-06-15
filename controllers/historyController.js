const EmergencyLog = require('../models/EmergencyLog');

// @desc    Get user's emergency history
// @route   GET /api/history
// @access  Private
const getHistory = async (req, res, next) => {
  try {
    const logs = await EmergencyLog.find({ userId: req.user._id })
      .sort({ timestamp: -1 })
      .exec();

    res.status(200).json({
      success: true,
      data: logs,
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  getHistory,
};
