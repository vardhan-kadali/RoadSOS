const mongoose = require('mongoose');

const emergencyLogSchema = new mongoose.Schema({
  userId: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: [true, 'Emergency log must belong to a user'],
    index: true,
  },
  riskScore: {
    type: Number,
    required: [true, 'Risk score is required'],
    min: [0, 'Risk score cannot be negative'],
    max: [100, 'Risk score cannot exceed 100'],
  },
  lastKnownLocation: {
    latitude: {
      type: Number,
      required: [true, 'Latitude of last known location is required'],
    },
    longitude: {
      type: Number,
      required: [true, 'Longitude of last known location is required'],
    }
  },
  emergencyStatus: {
    type: String,
    enum: ['PENDING', 'RESOLVED', 'DISPATCHED'],
    default: 'PENDING',
    trim: true,
  },
  severity: {
    type: String,
    enum: ['MINOR', 'MODERATE', 'SEVERE', 'CRITICAL'],
  },
  sensorData: {
    impactForce: Number,
    rotationForce: Number,
    speedChange: Number,
    inactivityDuration: Number
  },
  explanations: {
    type: [String],
  },
  aiSource: {
    type: String,
    enum: ['gemini', 'on_device'],
  },
  syncedFromOffline: {
    type: Boolean,
    default: false
  },
  timestamp: {
    type: Date,
    default: Date.now,
  }
}, {
  timestamps: true // Tracks when log was updated (e.g. status changes)
});

// Compound index to quickly find unresolved emergencies by user
emergencyLogSchema.index({ userId: 1, emergencyStatus: 1 });

const EmergencyLog = mongoose.model('EmergencyLog', emergencyLogSchema);

module.exports = EmergencyLog;
