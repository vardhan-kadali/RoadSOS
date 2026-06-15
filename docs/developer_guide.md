# RoadSOS - Developer Guide

Welcome to the RoadSOS developer documentation. This guide provides an overview of the system architecture, technology stack, and project structure to help you understand, maintain, and contribute to the codebase.

---

## System Architecture

RoadSOS is a full-stack application comprising:
1. **Frontend (Mobile App):** Built with Flutter. Handles local sensor processing, UI, offline capabilities, and voice interactions.
2. **Backend (API Server):** Built with Node.js and Express. Handles authentication, historical emergency logging, and proxies requests to cloud AI services.
3. **Database:** MongoDB, used for persisting users, emergency logs, and location histories.
4. **AI Integration:** Uses Google Gemini (both cloud APIs and on-device models) for intelligent risk assessment and the conversational safety assistant.

---

## Technology Stack

### Frontend
- **Framework:** Flutter / Dart
- **State Management:** StatefulWidgets & StreamControllers
- **Local Storage:** `shared_preferences` (auth/tokens) and SQLite (`sqflite`) for offline incident queuing.
- **Sensors & Location:** `sensors_plus`, `geolocator`
- **AI/ML:** `flutter_gemma` (on-device AI fallback), `speech_to_text`, `flutter_tts`

### Backend
- **Runtime:** Node.js
- **Framework:** Express.js
- **Database:** MongoDB & Mongoose
- **Authentication:** JWT (JSON Web Tokens) & bcryptjs
- **AI Service:** `@google/genai` (Gemini SDK)

---

## Project Structure

The repository contains both the backend and frontend in a unified structure.

### Root Level
- `server.js` - Backend entry point.
- `package.json` - Backend dependencies and scripts.
- `pubspec.yaml` - Frontend Flutter dependencies.
- `nodemon.json` - Configuration to ensure the backend only watches Node.js files (ignores Flutter build folders).

### Backend Directories
- `models/` - Mongoose schemas (`User.js`, `EmergencyLog.js`, `Location.js`).
- `controllers/` - Request handlers for APIs (e.g., `aiController.js`, `authController.js`).
- `routes/` - Express route definitions mapping URLs to controllers.
- `middleware/` - Custom Express middlewares (`authMiddleware.js`, `errorMiddleware.js`).
- `config/` - Database connection and configuration logic.

### Frontend Directories (`lib/`)
The Flutter app follows a feature-based architecture combined with core services.
- `lib/core/` - Reusable UI components (`widgets/`), theme definitions, and utility constants.
- `lib/features/` - UI screens grouped by feature:
  - `accident_detection/` - Crash verification and SOS countdown UI.
  - `auth/` - Login and signup flows.
  - `contacts/` - Emergency contact selection.
  - `safety_assistant/` - AI voice interaction screen.
  - `offline/` - Offline mode fallback UI.
- `lib/services/` - Singleton business logic and hardware interactors:
  - `sensor_service.dart` - Polls accelerometer and gyroscope.
  - `risk_engine.dart` - Calculates crash probability using physics heuristics and local AI.
  - `sync_service.dart` - Syncs offline SQLite incidents to MongoDB when online.
  - `safety_assistant_service.dart` - Orchestrates Speech-to-Text, Gemini logic, and Text-to-Speech.

---

## Key Workflows

### 1. Crash Detection Flow
1. `SensorService` constantly reads accelerometer and gyroscope data.
2. If thresholds are breached, `RiskEngine` analyzes the data snapshot.
3. If risk > threshold, `AccidentDetectorWidget` triggers `CrashVerificationOverlay`.
4. If not dismissed, `SosCountdownScreen` begins.
5. On timeout, an `EmergencyLog` is sent to the backend, and the `SafetyAssistantScreen` takes over.

### 2. Offline Syncing
1. `ConnectivityService` monitors network status.
2. If a crash occurs offline, the log is saved locally via `DatabaseService` (SQLite).
3. `SyncService` listens for connection restoration and pushes queued incidents to the backend.

---

## Development Guidelines

1. **Environment Variables:** Always use `.env` for secrets. Never commit API keys or MongoDB URIs.
2. **Token Consistency:** The frontend stores its JWT as `'auth_token'` in `SharedPreferences`. Ensure all API calls retrieve this exact key.
3. **Backend Nodemon:** Run the backend via `npm run dev`. The `nodemon.json` ensures it does not crash when Flutter compiles its build folder.
4. **Code Style (Flutter):** Run `flutter analyze` to ensure code quality before pushing. Resolve warnings related to deprecated members (e.g., using `.withValues()` instead of `.withOpacity()`).
