# WatchOut 👁️🚶‍♂️
> **Navigation Assistant for the Visually Impaired**

WatchOut is a Flutter-based mobile application designed to empower visually impaired users with independent navigation capabilities. It combines real-time GPS tracking, turn-by-turn walking directions, and AI-powered scene analysis to provide a safe and intuitive walking experience.

---

## 🌟 Key Features

### 🗣️ Voice-First Interface
- **Voice Input**: Users can simply hold the screen and speak their destination (e.g., "Take me to the nearest coffee shop").
- **Text-to-Speech (TTS)**: All instructions, descriptions, and feedback are spoken aloud, ensuring a completely eyes-free experience.

### 🗺️ Intelligent Navigation
- **Turn-by-Turn Directions**: Integrates with **Google Maps Directions API** to fetch precise walking routes.
- **Real-Time Tracking**: Uses **Geolocator** to track the user's position and update instructions as they move.
- **Route Polyline**: Visualizes the path on a map (for sighted assistants or debugging).

### 🤖 AI Scene Analysis (The "Eyes")
- **Object Detection**: Periodically captures images using the device's camera.
- **Contextual Awareness**: Powered by **Google Gemini 2.5 Flash**, the app analyzes the scene to identify obstacles, hazards, and landmarks.
- **Actionable Feedback**: Instead of generic descriptions, the AI provides urgent, safety-focused commands like *"Stop, car ahead"* or *"Walk forward, path clear"*.

---

## 🛠️ Technology Stack

| Component | Technology | Package |
|-----------|------------|---------|
| **Framework** | Flutter | `flutter` |
| **Language** | Dart | `dart` |
| **Maps & Routing** | Google Maps Platform | `google_maps_flutter`, `dio` |
| **AI Model** | Google Gemini (2.5 Flash) | `google_generative_ai` |
| **Location** | GPS / Geolocation | `geolocator` |
| **Camera** | CameraX / AVFoundation | `camera` |
| **Voice Output** | Text-to-Speech | `flutter_tts` |
| **Voice Input** | Speech-to-Text | `speech_to_text` |
| **State Management** | Provider | `provider` |

---

## 🏗️ Architecture & How It Works

The app follows a **Service-Oriented Architecture** managed by a central `AppProvider`.

### 1. Core Services (`lib/services/`)
- **`LocationService`**: Handles permission requests and provides a stream of GPS coordinates.
- **`NavigationService`**: Communicates with the Google Directions API to calculate routes and parse steps.
- **`CameraService`**: Manages the camera controller, optimized for low-resolution capture (QVGA) to ensure speed and minimize data usage.
- **`GeminiService`**: Sends captured images to the Gemini API. It uses a fallback strategy (trying `gemini-2.5-flash` and others) to ensure reliability.
- **`TtsService`**: Converts text strings into audible speech.
- **`SpeechService`**: Converts spoken user input into text for destination entry.

### 2. State Management (`lib/providers/app_provider.dart`)
The `AppProvider` acts as the brain of the application:
- It initializes all services on startup.
- It manages the application state (`idle` vs `navigating`).
- It coordinates the data flow: `GPS Update` -> `Check Route` -> `Capture Image` -> `AI Analysis` -> `Voice Feedback`.
- It implements concurrency control to prevent the AI from being overwhelmed by too many image requests.

### 3. User Interface (`lib/screens/`)
- **`HomeScreen`**: A simple, high-contrast interface with a large "Hold to Speak" button.
- **`NavigationScreen`**: The active drive mode. It shows a camera preview (for ensuring the lens isn't covered) and a map, but primarily serves as a host for the background logic.

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK installed.
- An Android/iOS device (Simulators have limited camera/GPS functionality).
- Google Maps API Key.
- Google Gemini API Key.

### Installation

1.  **Clone the repository:**
    ```bash
    git clone https://github.com/yourusername/watchout.git
    cd watchout
    ```

2.  **Install dependencies:**
    ```bash
    flutter pub get
    ```

3.  **Configure API Keys:**
    Open `lib/utils/constants.dart` and add your keys:
    ```dart
    class AppConstants {
      static const String geminiApiKey = 'YOUR_GEMINI_KEY';
      static const String googleMapsApiKey = 'YOUR_MAPS_KEY';
    }
    ```

4.  **Run the app:**
    ```bash
    flutter run
    ```

---

## 🔋 Performance Optimizations

- **Camera Resolution**: Set to `ResolutionPreset.low` to speed up image transfer and processing.
- **Concurrency Locks**: Prevents new AI requests if the previous one hasn't completed, avoiding "stuttering" or lag.
- **Startup Delay**: A 2-second buffer ensures the UI is fully rendered before heavy background tasks begin.

---

## 🔮 Future Improvements

- **Offline Mode**: Cache routes for navigation without internet.
- **Haptic Feedback**: Vibrate patterns for left/right turns.
- **More AI Models**: Integrate local object detection (e.g., TensorFlow Lite) for zero-latency obstacle avoidance.

---

Made with ❤️ for Accessibility.
