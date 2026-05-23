# RoadSOS Backend - AI-Powered Road Safety Emergency System

RoadSOS is an AI-powered road safety emergency backend that facilitates real-time location tracking, crash detection logging, and automated safety warnings. Designed to integrate easily with a mobile application or web app, it features specialized routes optimized for low-network situations, complete user authentication, and data persistency.

---

## 🛠️ Software Packages Used

The backend uses a standard Node.js and Express.js REST API stack with the following packages:

| Package | Version | Purpose |
| :--- | :--- | :--- |
| **express** | `^4.19.2` | Core web application framework for routing and handling requests. |
| **mongoose** | `^8.3.1` | ODM (Object Data Modeling) library for MongoDB Atlas configuration. |
| **dotenv** | `^16.4.5` | Loads configuration parameters from a `.env` file into process environment variables. |
| **cors** | `^2.8.5` | Enables Cross-Origin Resource Sharing for connecting securely with frontends (iOS/Android/Web). |
| **bcryptjs** | `^2.4.3` | Hashes and salts user passwords securely before storing in the database. |
| **jsonwebtoken** | `^9.0.2` | Creates and verifies JSON Web Tokens (JWT) for secure authentication. |
| **nodemon** | `^3.1.0` | Dev dependency that restarts the node application automatically when file changes are detected. |

---

## 🏗️ Backend Architecture

RoadSOS is designed using the **MVC (Model-View-Controller)** pattern. Because it is a REST API, the "View" is replaced by JSON responses returned to client applications.

```
                    ┌──────────────────────────┐
                    │      Client App (UI)     │
                    └────────────┬─────────────┘
                                 │ HTTP Request
                                 ▼
                     ┌───────────────────────┐
                     │       server.js       │ (Entry point, Middleware mounts)
                     └───────────┬───────────┘
                                 │ Router delegation
                                 ▼
                     ┌───────────────────────┐
                     │     routes/*.js       │ (Path definitions, Auth verification)
                     └───────────┬───────────┘
                                 │ Controller triggers
                                 ▼
                     ┌───────────────────────┐
                     │   controllers/*.js    │ (Business Logic, Validation)
                     └──────┬──────────┬─────┘
                Mongoose    │          │
                 Query      ▼          ▼
            ┌─────────────────┐      ┌─────────────────┐
            │   models/*.js   │      │   config/db.js  │ (Database Connection)
            └────────┬────────┘      └────────┬────────┘
                     │                        │
                     └───────────┬────────────┘
                                 │
                                 ▼
                     ┌───────────────────────┐
                     │     MongoDB Atlas     │ (Data Persistence Layer)
                     └───────────────────────┘
```

### Folder Structure
* `server.js` - Server initializer and route configurations.
* `config/db.js` - Configuration setup for MongoDB connection.
* `models/` - Schema specifications defining structures for collections.
* `controllers/` - Route handler callback definitions implementing core app functions.
* `routes/` - Request endpoint routers connecting paths to controller handlers.
* `middleware/` - Custom middlewares including security auth triggers and error fallbacks.

---

## 📋 Hackathon Submission Assumptions

For the context of this hackathon project, the following design decisions and assumptions were made:

1. **Low-Network Optimization**: Under extreme no-network or low-network conditions, mobile clients might compress or buffer GPS tracking logs and send them asynchronously in minimal batch packets. For this reason:
   - `POST /location/update` can accept an optional client timestamp. If unavailable, it falls back to the server arrival timestamp.
   - `POST /emergency` does not strictly require the current location coordinates. If the client fails to transmit location coordinates due to network disruption, the backend automatically queries the last known location history of that user in MongoDB.
2. **Mock AI Risk Engine**: In a fully deployed version, an edge AI model on the mobile client (accelerometer & audio trigger) determines crash severity. The client then passes this compiled `riskScore` (0–100) to the `/emergency` API.
3. **Database Availability**: A local MongoDB database URI fallback (`mongodb://localhost:27017/roadsos`) is supported in `.env` if the submitter does not have internet access or Mongo Atlas configured at testing time.

---

## 🚀 Installation & Local Execution

Follow these steps to run the server on your system:

### 1. Prerequisite
Ensure [Node.js](https://nodejs.org/) (v18 or higher) is installed on your computer.

### 2. Setup Configuration
Rename or duplicate the `.env.example` file to `.env`:
```bash
cp .env.example .env
```
Open `.env` and add your **MongoDB Atlas Connection URI**. If you wish to test it locally without Atlas, verify that your local MongoDB daemon is running and use the fallback URI `mongodb://localhost:27017/roadsos`.

### 3. Install Dependencies
Run the installation command in your terminal:
```bash
npm install
```

### 4. Running the Server
To launch the server in **development mode** (with hot-reload):
```bash
npm run dev
```

To run in **production mode**:
```bash
npm start
```

---

## 🔌 API Documentation & Examples

All API requests (except login & signup) require the inclusion of the JWT token in the `Authorization` header:
`Authorization: Bearer <your_jwt_token>`

### 1. Authentication APIs

#### A. Signup
- **Method & Route**: `POST /signup` (or `POST /api/signup`)
- **Headers**: `Content-Type: application/json`
- **Request Body**:
```json
{
  "name": "Alex Mercer",
  "email": "alex.mercer@gmail.com",
  "phone": "+15550199",
  "password": "securepassword123",
  "emergencyContacts": [
    {
      "name": "Jane Mercer",
      "phone": "+15550188"
    }
  ]
}
```
- **Response (201 Created)**:
```json
{
  "success": true,
  "message": "Registration successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "644bc82d61fe2199b0c001a1",
    "name": "Alex Mercer",
    "email": "alex.mercer@gmail.com",
    "phone": "+15550199",
    "emergencyContacts": [
      {
        "name": "Jane Mercer",
        "phone": "+15550188"
      }
    ]
  }
}
```

#### B. Login
- **Method & Route**: `POST /login` (or `POST /api/login`)
- **Headers**: `Content-Type: application/json`
- **Request Body**:
```json
{
  "email": "alex.mercer@gmail.com",
  "password": "securepassword123"
}
```
- **Response (200 OK)**:
```json
{
  "success": true,
  "message": "Login successful",
  "token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "user": {
    "id": "644bc82d61fe2199b0c001a1",
    "name": "Alex Mercer",
    "email": "alex.mercer@gmail.com",
    "phone": "+15550199",
    "emergencyContacts": [
      {
        "name": "Jane Mercer",
        "phone": "+15550188"
      }
    ]
  }
}
```

---

### 2. Protected APIs (Requires Authorization Header)

#### A. User Profile
- **Method & Route**: `GET /user/profile` (or `GET /api/user/profile`)
- **Headers**: `Authorization: Bearer <your_jwt_token>`
- **Response (200 OK)**:
```json
{
  "success": true,
  "message": "Profile retrieved successfully",
  "user": {
    "id": "644bc82d61fe2199b0c001a1",
    "name": "Alex Mercer",
    "email": "alex.mercer@gmail.com",
    "phone": "+15550199",
    "emergencyContacts": [
      {
        "name": "Jane Mercer",
        "phone": "+15550188"
      }
    ],
    "createdAt": "2026-05-23T12:00:00.000Z"
  }
}
```

#### B. Location Update
- **Method & Route**: `POST /location/update` (or `POST /api/location/update`)
- **Headers**: `Authorization: Bearer <your_jwt_token>`, `Content-Type: application/json`
- **Request Body**:
```json
{
  "latitude": 37.7749,
  "longitude": -122.4194,
  "timestamp": "2026-05-23T12:05:00.000Z" 
}
```
*(Note: timestamp is optional; if omitted, the server automatically appends the current timestamp)*
- **Response (201 Created)**:
```json
{
  "success": true,
  "message": "Location tracked successfully",
  "data": {
    "id": "644bc93361fe2199b0c001b2",
    "userId": "644bc82d61fe2199b0c001a1",
    "latitude": 37.7749,
    "longitude": -122.4194,
    "timestamp": "2026-05-23T12:05:00.000Z"
  }
}
```

#### C. Trigger Emergency
- **Method & Route**: `POST /emergency` (or `POST /api/emergency`)
- **Headers**: `Authorization: Bearer <your_jwt_token>`, `Content-Type: application/json`
- **Request Body (Normal Mode)**:
```json
{
  "riskScore": 85,
  "lastKnownLocation": {
    "latitude": 37.7749,
    "longitude": -122.4194
  }
}
```
- **Request Body (Low-Network Mode: missing lastKnownLocation)**:
```json
{
  "riskScore": 92
}
```
*(If location coordinates are absent, the server queries the database for the user's latest logged location data automatically)*
- **Response (201 Created)**:
```json
{
  "success": true,
  "message": "Emergency alert logged successfully. Relief dispatch sequence initiated.",
  "data": {
    "id": "644bca1161fe2199b0c001c3",
    "userId": "644bc82d61fe2199b0c001a1",
    "riskScore": 85,
    "lastKnownLocation": {
      "latitude": 37.7749,
      "longitude": -122.4194
    },
    "emergencyStatus": "PENDING",
    "timestamp": "2026-05-23T12:10:00.000Z"
  }
}
```
