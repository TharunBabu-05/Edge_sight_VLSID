# Flutter App Configuration

## Backend URL Configuration

Before running the app, update the backend URL in `lib/services/api_service.dart`:

```dart
static const String baseUrl = 'http://YOUR_DEVICE_IP:5000';
```

Replace `YOUR_DEVICE_IP` with:
- Your computer's local IP address (e.g., `192.168.1.100`)
- Or use `10.0.2.2` if running on Android emulator

## Installation Steps

1. **Install Flutter Dependencies**
   ```bash
   cd flutter_app
   flutter pub get
   ```

2. **Run the Backend Server**
   Make sure your Flask backend is running:
   ```bash
   python app.py
   ```

3. **Connect Android Device**
   - Enable USB debugging on your Android device
   - Connect via USB or use wireless debugging
   - Verify connection: `flutter devices`

4. **Run the Flutter App**
   ```bash
   flutter run
   ```

## Features

### Home Screen
- Voice assistant with hold-to-talk functionality
- Real-time chat messages with Gemini AI
- Text-to-speech for AI responses
- Navigation to OCR and Detection screens

### OCR Screen
- Live camera capture
- Tesseract OCR text recognition
- Auto text-to-speech output
- Auto-return to home after completion

### Object Detection Screen
- Live camera capture
- FPGA-accelerated YOLO detection
- Object counting (e.g., "3 person, 2 chair")
- Auto text-to-speech output
- Auto-return to home after completion

## Responsive Design

All screens are optimized for mobile devices with:
- Flexible layouts using MediaQuery
- Proper padding and spacing
- Maximum width constraints for better readability
- Landscape/portrait orientation support

## Permissions

The app requires:
- Internet access
- Microphone (for voice input)
- Camera (future feature)
- Storage (for caching)

All permissions are configured in `android/app/src/main/AndroidManifest.xml`

## Troubleshooting

1. **Connection Error**: Ensure your phone and computer are on the same network
2. **Permission Denied**: Grant all permissions in Android settings
3. **Build Error**: Run `flutter clean` then `flutter pub get`
4. **Camera Issues**: Make sure backend server is running on the correct device
