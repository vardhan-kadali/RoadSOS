# RoadSOS - Installation Guide

Welcome to the RoadSOS project! This guide will walk you through the step-by-step process of setting up the RoadSOS backend (Node.js) and frontend (Flutter) on your local machine.

## Prerequisites

Before you begin, ensure you have the following installed on your system:

1. **Node.js** (v16 or higher) - [Download here](https://nodejs.org/)
2. **Flutter SDK** (v3.0 or higher) - [Download here](https://flutter.dev/docs/get-started/install)
3. **MongoDB** - Either a local installation or a cloud cluster (e.g., [MongoDB Atlas](https://www.mongodb.com/cloud/atlas))
4. **Google Gemini API Key** - Get it from [Google AI Studio](https://aistudio.google.com/)

---

## Step 1: Clone the Repository

If you haven't already, clone the project repository to your local machine:

```bash
git clone <repository_url>
cd RoadSOS
```

*(Note: Both the backend and frontend code reside in the same repository for this project.)*

---

## Step 2: Backend Setup (Node.js)

The backend is an Express.js server that handles authentication, database storage, and cloud AI processing.

1. **Navigate to the root directory** (where `package.json` is located).
2. **Install dependencies:**
   ```bash
   npm install
   ```
3. **Configure Environment Variables:**
   - Copy the example `.env` file to create your own configuration:
     ```bash
     # Windows (Command Prompt)
     copy .env.example .env

     # Mac/Linux
     cp .env.example .env
     ```
   - Open the `.env` file and fill in your credentials:
     - `MONGODB_URI`: Your MongoDB connection string (e.g., `mongodb+srv://<user>:<pass>@cluster.mongodb.net/roadsos`)
     - `GEMINI_API_KEY`: Your Google Gemini API key
     - `JWT_SECRET`: A secure random string for JWT token generation.
4. **Start the Development Server:**
   ```bash
   npm run dev
   ```
   The server should start on `http://localhost:5000`. You should see `🚀 RoadSOS Server initialized...` in the console.

---

## Step 3: Frontend Setup (Flutter)

The frontend is a Flutter application that runs on mobile devices and handles real-time sensor monitoring, UI, and local offline tasks.

1. **Ensure your Flutter environment is ready:**
   ```bash
   flutter doctor
   ```
   Resolve any missing dependencies (like Android Studio or Xcode).
2. **Install Flutter packages:**
   ```bash
   flutter pub get
   ```
3. **Run the application:**
   Connect a physical device or start an emulator/simulator.
   ```bash
   # View available devices
   flutter devices

   # Run on the desired device (e.g., android, ios, chrome)
   flutter run -d <device_name_or_id>
   ```

*(Note: For the best experience and to utilize hardware sensors like the accelerometer and gyroscope, running the app on a **physical mobile device** is highly recommended.)*

---

## Troubleshooting

- **MongoDB Connection Error (`ECONNREFUSED` or `URI undefined`):** 
  - Ensure your `.env` file is properly named and located in the root directory alongside `server.js`.
  - Check your MongoDB Atlas Network Access settings and ensure your current IP address is whitelisted (`0.0.0.0/0` for all IPs).
- **Flutter Build Errors:**
  - Run `flutter clean` and then `flutter pub get` again to clear cached build artifacts.
- **Port 5000 already in use:**
  - If the backend fails to start because port 5000 is occupied, find and kill the process using that port, or change the `PORT` variable in your `.env` file and update the `AppConstants.baseUrl` in the Flutter code.
