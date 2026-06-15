# RoadSOS

A backend system for detecting and responding to road accidents in real time.

Built for the Road Safety Hackathon 2026 hosted by IIT Madras.

---

## The Problem

India records one of the highest road accident fatality rates in the world. A big reason people die is not just the crash itself — it is the delay in getting help. Most of the time, no one around knows who to call, and the victim cannot call themselves.

RoadSOS tries to solve that. A mobile app paired with this backend can detect a crash automatically using the phone's sensors, then trigger an emergency alert without the user doing anything.

---

## What This Backend Handles

- Register and log in users, storing emergency contacts during signup
- Track the user's GPS location continuously while they are driving
- Accept a crash risk score from the mobile app and log an emergency alert
- If the GPS data does not come through (bad network area), the backend fetches the last saved location from the database and uses that instead
- Supports optional client-side timestamps so location data can be buffered offline and synced later

---

## Tech Used

- Node.js and Express for the API server
- MongoDB Atlas with Mongoose for storing users, locations, and emergency records
- bcryptjs for password hashing
- jsonwebtoken for auth tokens on protected routes
- dotenv for environment config
- nodemon during development
- Flutter for the Frontend App

---

## Folder Structure

```
RoadSOS/
├── server.js        - starts the server, loads middleware
├── config/
│   └── db.js        - connects to MongoDB
├── models/          - schemas for User, Location, Emergency
├── controllers/     - logic for each route
├── routes/          - maps URLs to controllers
├── middleware/      - JWT verification, error handling
├── lib/             - Flutter frontend source code
├── android/         - Android build files
└── ios/             - iOS build files
```

---

## Running It Locally

Make sure Node.js v18+ is installed.

```bash
git clone https://github.com/vardhan-kadali/RoadSOS.git
cd RoadSOS
npm install
```

Copy the example env file and add your MongoDB URI:
```bash
cp .env.example .env
```

If you do not have MongoDB Atlas, you can use a local instance with:
```
MONGO_URI=mongodb://localhost:27017/roadsos
```

Start the server:
```bash
npm run dev    # development with auto-restart
npm start      # production
```

For the Flutter frontend:
```bash
flutter pub get
flutter run
```

---

## API Reference

Protected routes need this header:
```
Authorization: Bearer <token>
```

### POST /signup
Creates a new user account.
```json
{
  "name": "Vardhan",
  "email": "vardhan@example.com",
  "phone": "+919876543210",
  "password": "yourpassword",
  "emergencyContacts": [
    { "name": "Dad", "phone": "+919876543211" }
  ]
}
```

### POST /login
Returns a JWT token on success.
```json
{
  "email": "vardhan@example.com",
  "password": "yourpassword"
}
```

### GET /user/profile
Returns the logged-in user's details. Requires auth header.

### POST /location/update
Logs the current GPS coordinates. Timestamp is optional.
```json
{
  "latitude": 16.5062,
  "longitude": 80.6480,
  "timestamp": "2026-05-23T12:05:00.000Z"
}
```

### POST /emergency
Triggers an emergency alert with a crash risk score (0-100).

Normal mode:
```json
{
  "riskScore": 85,
  "lastKnownLocation": { "latitude": 16.5062, "longitude": 80.6480 }
}
```

Low-network mode (no GPS data from client):
```json
{
  "riskScore": 92
}
```
When location is missing, the server automatically pulls the last saved location for that user from the database.

---

## A Few Things Worth Noting

The AI crash detection part (using accelerometer and mic data) runs on the mobile client side. The app calculates a risk score between 0 and 100 and sends it here. This backend does not do the detection itself — it handles everything after.

The low-network fallback was something I specifically thought about because a lot of accident-prone highways in India have poor connectivity. If the GPS ping does not reach the server at the moment of the crash, the system still has a last known location to work with.

---
