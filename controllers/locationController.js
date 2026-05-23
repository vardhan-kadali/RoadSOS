const Location = require('../models/Location');

// @desc    Update/Log user location coordinate
// @route   POST /api/location/update
// @access  Private
const updateLocation = async (req, res, next) => {
  try {
    const { latitude, longitude, timestamp } = req.body;

    // Check required fields
    if (latitude === undefined || longitude === undefined) {
      res.status(400);
      throw new Error('Please provide both latitude and longitude coordinates');
    }

    // Save location log
    const locationLog = await Location.create({
      userId: req.user._id,
      latitude,
      longitude,
      timestamp: timestamp ? new Date(timestamp) : undefined, // fallback to Mongoose schema default Date.now
    });

    res.status(201).json({
      success: true,
      message: 'Location tracked successfully',
      data: {
        id: locationLog._id,
        userId: locationLog.userId,
        latitude: locationLog.latitude,
        longitude: locationLog.longitude,
        timestamp: locationLog.timestamp,
      },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  updateLocation,
};
