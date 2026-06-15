const assert = require('assert');
const jwt = require('jsonwebtoken');

process.env.PORT = '5001';
process.env.JWT_SECRET = 'test_secret_key_123456';
process.env.NODE_ENV = 'test';
process.env.MONGODB_URI = 'mongodb://mock-connection-uri';

console.log('\n=========================================');
console.log('Starting RoadSOS backend unit verification');
console.log('=========================================\n');

let User;
let Location;
let EmergencyLog;
let authController;
let userController;
let locationController;
let emergencyController;
let protect;

try {
  console.log('Checking component imports and syntax...');
  User = require('./models/User');
  Location = require('./models/Location');
  EmergencyLog = require('./models/EmergencyLog');
  ({ protect } = require('./middleware/authMiddleware'));
  require('./middleware/errorMiddleware');
  require('./config/db');
  authController = require('./controllers/authController');
  userController = require('./controllers/userController');
  locationController = require('./controllers/locationController');
  emergencyController = require('./controllers/emergencyController');
  console.log('All models, middleware, controllers, and config imported successfully.');
} catch (error) {
  console.error('Import check failed:', error);
  process.exit(1);
}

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

const swapMethod = (object, methodName, replacement) => {
  const original = object[methodName];
  object[methodName] = replacement;
  return () => {
    object[methodName] = original;
  };
};

async function runTests() {
  let testsFailed = 0;
  let testsPassed = 0;

  const runTest = async (name, fn) => {
    try {
      await fn();
      console.log(`  [PASS] ${name}`);
      testsPassed++;
    } catch (err) {
      console.error(`  [FAIL] ${name}`);
      console.error(`         Reason: ${err.message}`);
      testsFailed++;
    }
  };

  await runTest('Signup Controller - successful user creation', async () => {
    const restoreFindOne = swapMethod(User, 'findOne', async () => null);
    const restoreCreate = swapMethod(User, 'create', async (data) => ({
      _id: '644bc82d61fe2199b0c001a1',
      ...data,
      comparePassword: async () => true,
    }));

    try {
      const req = {
        body: {
          name: 'John Doe',
          email: 'john@example.com',
          phone: '1234567890',
          password: 'password123',
          emergencyContacts: [{ name: 'Jane Doe', phone: '9876543210' }],
        },
      };
      const res = mockResponse();

      await authController.signup(req, res, (err) => {
        if (err) throw err;
      });

      assert.strictEqual(res.statusCode, 201);
      assert.strictEqual(res.jsonData.success, true);
      assert.strictEqual(res.jsonData.user.email, 'john@example.com');
      assert.ok(res.jsonData.token);
      assert.strictEqual(jwt.verify(res.jsonData.token, process.env.JWT_SECRET).id, '644bc82d61fe2199b0c001a1');
    } finally {
      restoreFindOne();
      restoreCreate();
    }
  });

  await runTest('Login Controller - authentication credentials verification', async () => {
    const restoreFindOne = swapMethod(User, 'findOne', async () => ({
      _id: '644bc82d61fe2199b0c001a1',
      name: 'John Doe',
      email: 'john@example.com',
      phone: '1234567890',
      emergencyContacts: [{ name: 'Jane Doe', phone: '9876543210' }],
      comparePassword: async (pwd) => pwd === 'password123',
    }));

    try {
      const req = {
        body: {
          email: 'john@example.com',
          password: 'password123',
        },
      };
      const res = mockResponse();

      await authController.login(req, res, (err) => {
        if (err) throw err;
      });

      assert.strictEqual(res.statusCode, 200);
      assert.strictEqual(res.jsonData.success, true);
      assert.strictEqual(res.jsonData.user.email, 'john@example.com');
      assert.ok(res.jsonData.token);
      assert.strictEqual(jwt.verify(res.jsonData.token, process.env.JWT_SECRET).id, '644bc82d61fe2199b0c001a1');
    } finally {
      restoreFindOne();
    }
  });

  await runTest('Profile Controller - fetch profile from req.user context', async () => {
    const req = {
      user: {
        _id: '644bc82d61fe2199b0c001a1',
        name: 'John Doe',
        email: 'john@example.com',
        phone: '1234567890',
        emergencyContacts: [{ name: 'Jane Doe', phone: '9876543210' }],
        createdAt: '2026-05-23T12:00:00.000Z',
      },
    };
    const res = mockResponse();

    await userController.getProfile(req, res, (err) => {
      if (err) throw err;
    });

    assert.strictEqual(res.statusCode, 200);
    assert.strictEqual(res.jsonData.success, true);
    assert.strictEqual(res.jsonData.user.email, 'john@example.com');
  });

  await runTest('Location Controller - logging user coordinate', async () => {
    const restoreCreate = swapMethod(Location, 'create', async (data) => ({
      _id: '644bc93361fe2199b0c001b2',
      ...data,
    }));

    try {
      const req = {
        user: { _id: '644bc82d61fe2199b0c001a1' },
        body: {
          latitude: 37.7749,
          longitude: -122.4194,
        },
      };
      const res = mockResponse();

      await locationController.updateLocation(req, res, (err) => {
        if (err) throw err;
      });

      assert.strictEqual(res.statusCode, 201);
      assert.strictEqual(res.jsonData.success, true);
      assert.strictEqual(res.jsonData.data.latitude, 37.7749);
      assert.strictEqual(res.jsonData.data.longitude, -122.4194);
    } finally {
      restoreCreate();
    }
  });

  await runTest('Emergency Controller - log alert with coordinates provided', async () => {
    const restoreCreate = swapMethod(EmergencyLog, 'create', async (data) => ({
      _id: '644bca1161fe2199b0c001c3',
      ...data,
    }));

    try {
      const req = {
        user: { _id: '644bc82d61fe2199b0c001a1' },
        body: {
          riskScore: 75,
          lastKnownLocation: {
            latitude: 12.9716,
            longitude: 77.5946,
          },
        },
      };
      const res = mockResponse();

      await emergencyController.triggerEmergency(req, res, (err) => {
        if (err) throw err;
      });

      assert.strictEqual(res.statusCode, 201);
      assert.strictEqual(res.jsonData.success, true);
      assert.strictEqual(res.jsonData.data.riskScore, 75);
      assert.strictEqual(res.jsonData.data.lastKnownLocation.latitude, 12.9716);
    } finally {
      restoreCreate();
    }
  });

  await runTest('Emergency Controller - low-network fallback to historical location database log', async () => {
    const restoreEmergencyCreate = swapMethod(EmergencyLog, 'create', async (data) => ({
      _id: '644bca1161fe2199b0c001c3',
      ...data,
    }));
    const restoreFindOne = swapMethod(Location, 'findOne', () => ({
      sort: () => ({
        exec: async () => ({
          latitude: 13.0827,
          longitude: 80.2707,
        }),
      }),
    }));

    try {
      const req = {
        user: { _id: '644bc82d61fe2199b0c001a1' },
        body: {
          riskScore: 92,
        },
      };
      const res = mockResponse();

      await emergencyController.triggerEmergency(req, res, (err) => {
        if (err) throw err;
      });

      assert.strictEqual(res.statusCode, 201);
      assert.strictEqual(res.jsonData.success, true);
      assert.strictEqual(res.jsonData.data.riskScore, 92);
      assert.strictEqual(res.jsonData.data.lastKnownLocation.latitude, 13.0827);
      assert.strictEqual(res.jsonData.data.lastKnownLocation.longitude, 80.2707);
    } finally {
      restoreEmergencyCreate();
      restoreFindOne();
    }
  });

  await runTest('Auth Middleware - protect blocks request without Bearer token', async () => {
    const req = {
      headers: {},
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
  console.log(`Test results: ${testsPassed} passed, ${testsFailed} failed.`);
  console.log('-----------------------------------------');

  if (testsFailed > 0) {
    console.error('\nSome verification tests failed. Please inspect the logs.');
    process.exit(1);
  }

  console.log('\nAll controllers, middleware, and logic passed unit verification!\n');
  process.exit(0);
}

runTests().catch((err) => {
  console.error('Fatal test runner error:', err);
  process.exit(1);
});
