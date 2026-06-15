const EmergencyLog = require('../models/EmergencyLog');
const Location = require('../models/Location');

// @desc    Trigger/Create emergency alert log
// @route   POST /api/emergency
// @access  Private
const triggerEmergency = async (req, res, next) => {
  try {
    const { 
      riskScore, 
      lastKnownLocation, 
      timestamp,
      severity,
      sensorData,
      explanations,
      aiSource,
      syncedFromOffline
    } = req.body;

    if (riskScore === undefined) {
      res.status(400);
      throw new Error('Please provide a riskScore for the emergency');
    }

    let finalLocation = lastKnownLocation;

    // Fallback: If lastKnownLocation is not provided by the client (e.g. low-network mode/minimal transmission),
    // we query the Locations collection to find this user's most recently tracked coordinates.
    if (!finalLocation || finalLocation.latitude === undefined || finalLocation.longitude === undefined) {
      console.log(`[Emergency Trigger] lastKnownLocation missing in request. Querying history for userId: ${req.user._id}...`);
      const latestLocation = await Location.findOne({ userId: req.user._id })
        .sort({ timestamp: -1 })
        .exec();

      if (latestLocation) {
        finalLocation = {
          latitude: latestLocation.latitude,
          longitude: latestLocation.longitude
        };
        console.log(`[Emergency Trigger] Fallback successful. Found last location: Lat ${finalLocation.latitude}, Lng ${finalLocation.longitude}`);
      } else {
        res.status(400);
        throw new Error('Please provide lastKnownLocation. No historical location tracks found for this user to fall back on.');
      }
    }

    // Save emergency alert log
    const emergencyLog = await EmergencyLog.create({
      userId: req.user._id,
      riskScore,
      lastKnownLocation: finalLocation,
      emergencyStatus: 'PENDING',
      severity,
      sensorData,
      explanations,
      aiSource,
      syncedFromOffline,
      timestamp: timestamp ? new Date(timestamp) : undefined,
    });

    res.status(201).json({
      success: true,
      message: 'Emergency alert logged successfully. Relief dispatch sequence initiated.',
      data: {
        id: emergencyLog._id,
        userId: emergencyLog.userId,
        riskScore: emergencyLog.riskScore,
        lastKnownLocation: emergencyLog.lastKnownLocation,
        emergencyStatus: emergencyLog.emergencyStatus,
        timestamp: emergencyLog.timestamp,
      },
    });
  } catch (error) {
    next(error);
  }
};

module.exports = {
  triggerEmergency,
};
