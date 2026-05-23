const assert = require('assert');
const jwt = require('jsonwebtoken');

// Set environment variables for testing
process.env.PORT = 5001;
process.env.JWT_SECRET = 'test_secret_key_123456';
process.env.NODE_ENV = 'test';
process.env.MONGODB_URI = 'mongodb://mock-connection-uri';

console.log('\n=========================================');
console.log('🧪 Starting RoadSOS Backend Unit Verification');
console.log('=========================================\n');

// 1. Verify file imports and syntax correctness
try {
  console.log('🔄 Checking component imports and syntax...');
  const User = require('./models/User');
  const Location = require('./models/Location');
  const EmergencyLog = require('./models/EmergencyLog');
  const authMiddleware = require('./middleware/authMiddleware');
  const errorMiddleware = require('./middleware/errorMiddleware');
  const db = require('./config/db');
  
  console.log('✔ All models, middleware, and config imported successfully.');
} catch (error) {
  console.error('✖ Import check failed:', error);
  process.exit(1);
}

// 2. Unit tests for Controllers and Middleware
async function runTests() {
  let testsFailed = 0;
  let testsPassed = 0;

  const runTest = async (name, fn) => {
    try {
      await fn();
      console.log(`  ✔ [PASS] ${name}`);
      testsPassed++;
    } catch (err) {
      console.error(`  ✖ [FAIL] ${name}`);
      console.error(`         Reason: ${err.message}`);
      testsFailed++;
    }
  };

  const User = require('./models/User');
  const Location = require('./models/Location');
  const EmergencyLog = require('./models/EmergencyLog');
  const authController = require('./controllers/authController');
  const userController = require('./controllers/userController');
  const locationController = require('./controllers/locationController');
  const emergencyController = require('./controllers/emergencyController');
  const { protect } = require('./middleware/authMiddleware');

  // Helper to create mock Express Response
  const mockResponse = () => {
    const res = {};
    res.status = (code) => {
      res.statusCode = code;
      return res;
    };
    res.json = (data) => {
      res.jsonData = data;
      return res;
    };
    res.statusCode = 200;
    return res;
  };

  // Test 1: User Signup Controller
  await runTest('Signup Controller - successful user creation', async () => {
    // Mock Mongoose model calls
    const originalFindOne = User.findOne;
    const originalCreate = User.create;
    
    User.findOne = async () => null; // Mock email doesn't exist yet
    User.create = async (data) => ({
      _id: '644bc82d61fe2199b0c001a1',
      ...data,
      comparePassword: async () => true
    });

    const req = {
      body: {
        name: 'John Doe',
        email: 'john@example.com',
        phone: '1234567890',
        password: 'password123',
        emergencyContacts: [{ name: 'Jane Doe', phone: '9876543210' }]
      }
    };
    const res = mockResponse();

    await authController.signup(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 201);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.user.email, 'john@example.com');
    assert.ok(res.jsonData.token);

    // Restore Mongoose methods
    User.findOne = originalFindOne;
    User.create = originalCreate;
  });

  // Test 2: User Login Controller
  await runTest('Login Controller - authentication credentials verification', async () => {
    const originalFindOne = User.findOne;

    User.findOne = async () => ({
      _id: '644bc82d61fe2199b0c001a1',
      name: 'John Doe',
      email: 'john@example.com',
      phone: '1234567890',
      emergencyContacts: [{ name: 'Jane Doe', phone: '9876543210' }],
      comparePassword: async (pwd) => pwd === 'password123'
    });

    const req = {
      body: {
        email: 'john@example.com',
        password: 'password123'
      }
    };
    const res = mockResponse();

    await authController.login(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 200);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.user.email, 'john@example.com');
    assert.ok(res.jsonData.token);

    User.findOne = originalFindOne;
  });

  // Test 3: User Profile Controller
  await runTest('Profile Controller - fetch profile from req.user context', async () => {
    const req = {
      user: {
        _id: '644bc82d61fe2199b0c001a1',
        name: 'John Doe',
        email: 'john@example.com',
        phone: '1234567890',
        emergencyContacts: [{ name: 'Jane Doe', phone: '9876543210' }],
        createdAt: '2026-05-23T12:00:00.000Z'
      }
    };
    const res = mockResponse();

    await userController.getProfile(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 200);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.user.email, 'john@example.com');
  });

  // Test 4: Location Tracking Update
  await runTest('Location Controller - logging user coordinate', async () => {
    const originalCreate = Location.create;

    Location.create = async (data) => ({
      _id: '644bc93361fe2199b0c001b2',
      ...data
    });

    const req = {
      user: { _id: '644bc82d61fe2199b0c001a1' },
      body: {
        latitude: 37.7749,
        longitude: -122.4194
      }
    };
    const res = mockResponse();

    await locationController.updateLocation(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 201);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.data.latitude, 37.7749);
    assert.strictEqual(res.jsonData.data.longitude, -122.4194);

    Location.create = originalCreate;
  });

  // Test 5: Emergency Log Trigger with lastKnownLocation provided
  await runTest('Emergency Controller - log alert with coordinates provided', async () => {
    const originalCreate = EmergencyLog.create;

    EmergencyLog.create = async (data) => ({
      _id: '644bca1161fe2199b0c001c3',
      ...data
    });

    const req = {
      user: { _id: '644bc82d61fe2199b0c001a1' },
      body: {
        riskScore: 75,
        lastKnownLocation: {
          latitude: 12.9716,
          longitude: 77.5946
        }
      }
    };
    const res = mockResponse();

    await emergencyController.triggerEmergency(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 201);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.data.riskScore, 75);
    assert.strictEqual(res.jsonData.data.lastKnownLocation.latitude, 12.9716);

    EmergencyLog.create = originalCreate;
  });

  // Test 6: Emergency Log Trigger with low-network database fallback
  await runTest('Emergency Controller - low-network fallback to historical location database log', async () => {
    const originalCreate = EmergencyLog.create;
    const originalFindOne = Location.findOne;

    Location.findOne = () => ({
      sort: () => ({
        exec: async () => ({
          latitude: 13.0827,
          longitude: 80.2707
        })
      })
    });

    EmergencyLog.create = async (data) => ({
      _id: '644bca1161fe2199b0c001c3',
      ...data
    });

    const req = {
      user: { _id: '644bc82d61fe2199b0c001a1' },
      body: {
        riskScore: 92
        // no coordinates passed
      }
    };
    const res = mockResponse();

    await emergencyController.triggerEmergency(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 201);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.data.riskScore, 92);
    // Checked if coordinates from Location history mock were retrieved
    assert.strictEqual(res.jsonData.data.lastKnownLocation.latitude, 13.0827);
    assert.strictEqual(res.jsonData.data.lastKnownLocation.longitude, 80.2707);

    EmergencyLog.create = originalCreate;
    Location.findOne = originalFindOne;
  });

  // Test 7: JWT Auth Middleware protection check
  await runTest('Auth Middleware - protect blocks request without Bearer token', async () => {
    const req = {
      headers: {} // No Authorization header
    };
    const res = mockResponse();
    let nextCalled = false;

    await protect(req, res, () => {
      nextCalled = true;
    });

    assert.strictEqual(nextCalled, false);
    assert.strictEqual(res.statusCode, 401);
    assert.strictEqual(res.jsonData.success, false);
  });

  console.log('\n-----------------------------------------');
  console.log(`📊 Test Results: ${testsPassed} passed, ${testsFailed} failed.`);
  console.log('-----------------------------------------');

  if (testsFailed > 0) {
    console.error('\n✖ Some verification tests failed. Please inspect the logs.');
    process.exit(1);
  } else {
    console.log('\n✔ All controllers, middleware, and logic are fully functional and pass unit verification!\n');
    process.exit(0);
  }
}

// Start tests
runTests().catch(err => {
  console.error('Fatal test runner error:', err);
  process.exit(1);
});
