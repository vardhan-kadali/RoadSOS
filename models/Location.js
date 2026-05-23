const mongoose = require('mongoose');

const locationSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Location log must belong to a user'],
    index: true, // Speeds up queries searching by user
  },
  latitude: {
    type: Number,
    required: [true, 'Latitude is required'],
    min: [-90, 'Latitude must be between -90 and 90'],
    max: [90, 'Latitude must be between -90 and 90'],
  },
  longitude: {
    type: Number,
    required: [true, 'Longitude is required'],
    min: [-180, 'Longitude must be between -180 and 180'],
    max: [180, 'Longitude must be between -180 and 180'],
  },
  timestamp: {
    type: Date,
    default: Date.now,
  }
}, {
  // Since this is a log collection, we only need basic timestamp tracking
  versionKey: false
});

// Create index on userId and timestamp for efficient query performance (e.g., retrieving latest location)
locationSchema.index({ userId: 1, timestamp: -1 });

const Location = mongoose.model('Location', locationSchema);

module.exports = Location;
