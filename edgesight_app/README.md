# EdgeSight Flutter App

A Flutter mobile application for Android that provides an AI-powered voice assistant with multiple modules including OCR scanning, object detection, AI diary, medical assistance, mental health checkup, and parental mode analytics.

## Features

- **🎙️ Voice Assistant**: Main AI chatbot powered by Gemini 2.0 Flash
- **📖 AI Diary**: Voice-recorded daily journal with AI-powered entries
- **🏥 Medical Assistance**: Voice-input health tips and AI suggestions
- **🧠 Mental Health Checkup**: Voice and face emotion detection with wellbeing tips
- **👨‍👩‍👧 Parental Mode**: Daily usage analytics and activity tracking
- **📝 OCR Scanner**: Text recognition from camera images
- **🎯 Object Detection**: FPGA-powered YOLO object detection

## Project Structure

```
edgesight_app/
├── android/                    # Android native configuration
│   └── app/
│       └── src/main/
│           ├── AndroidManifest.xml
│           ├── kotlin/.../MainActivity.kt
│           └── res/
├── lib/
│   ├── main.dart               # App entry point
│   ├── core/
│   │   ├── theme/
│   │   │   └── app_theme.dart  # Colors, gradients, typography
│   │   ├── providers/
│   │   │   └── app_state_provider.dart
│   │   ├── services/
│   │   │   ├── api_service.dart      # Backend API calls
│   │   │   ├── gemini_service.dart   # Direct Gemini AI integration
│   │   │   └── speech_service.dart   # TTS & Speech recognition
│   │   └── widgets/
│   │       └── common_widgets.dart   # Reusable UI components
│   └── features/
│       ├── home/screens/home_screen.dart
│       ├── diary/screens/diary_screen.dart
│       ├── medical/screens/medical_screen.dart
│       ├── mental_health/screens/mental_health_screen.dart
│       ├── parental/screens/parental_screen.dart
│       ├── ocr/screens/ocr_screen.dart
│       └── object_detection/screens/object_detection_screen.dart
├── .env                        # API keys (not in version control)
└── pubspec.yaml                # Dependencies
```

## Prerequisites

- Flutter SDK 3.0.0 or higher
- Android Studio with Android SDK
- Python 3.8+ (for backend)
- Gemini API key from Google AI Studio

## Setup Instructions

### 1. Configure API Keys

Edit the `.env` file in the project root:

```env
GEMINI_API_KEY=your_actual_gemini_api_key_here
BACKEND_URL=http://10.0.2.2:5000
```

**Note**: `10.0.2.2` is the Android emulator's alias for your host machine's `localhost`.

For physical devices, use your computer's local IP address:
```env
BACKEND_URL=http://192.168.x.x:5000
```

### 2. Start the Python Backend

From the parent `edgesight` folder:

```bash
cd c:\Users\tharu\Downloads\edgesight
python app.py
```

The backend runs on port 5000 by default.

### 3. Install Flutter Dependencies

```bash
cd edgesight_app
flutter pub get
```

### 4. Run the App

**For Emulator:**
```bash
flutter run
```

**For Physical Device:**
```bash
flutter run -d <device_id>
```

List available devices:
```bash
flutter devices
```

### 5. Build Release APK

```bash
flutter build apk --release
```

The APK will be generated at `build/app/outputs/flutter-apk/app-release.apk`

## Dependencies

| Package | Purpose |
|---------|---------|
| `http` | REST API calls |
| `provider` | State management |
| `speech_to_text` | Voice recognition |
| `flutter_tts` | Text-to-speech |
| `google_generative_ai` | Gemini AI integration |
| `flutter_dotenv` | Environment variables |
| `sqflite` | Local database |
| `intl` | Date formatting |
| `permission_handler` | Runtime permissions |
| `shared_preferences` | Local storage |
| `google_fonts` | Custom fonts |
| `flutter_animate` | UI animations |

## Required Permissions

- **RECORD_AUDIO**: Voice recognition
- **INTERNET**: API calls
- **CAMERA**: OCR and object detection (via backend)

## Backend API Endpoints

The app communicates with the Flask backend for:

| Endpoint | Description |
|----------|-------------|
| `/start`, `/stop`, `/get_latest` | Main voice assistant |
| `/diary_*` | AI Diary operations |
| `/medical_*` | Medical assistance |
| `/mental_*` | Mental health checkup |
| `/analytics/*` | Parental mode data |
| `/ocr_*` | OCR scanning |
| `/detect_*` | Object detection |

## Troubleshooting

### Network Issues
- Ensure `android:usesCleartextTraffic="true"` is in AndroidManifest.xml
- Check the `network_security_config.xml` allows your backend IP

### Speech Recognition Not Working
- Grant microphone permissions
- Check the device has Google Speech Services installed

### Backend Connection Failed
- Verify the Flask server is running
- Use correct IP (10.0.2.2 for emulator, local IP for device)
- Ensure both devices are on the same network

## License

This project is for educational purposes.
