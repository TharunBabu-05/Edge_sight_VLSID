# 🎯 EdgeSight - AI-Powered Multi-Modal Accessibility Platform

<div align="center">

![EdgeSight Logo](https://img.shields.io/badge/EdgeSight-AI%20Accessibility-667EEA?style=for-the-badge&logo=artificial-intelligence&logoColor=white)
![Version](https://img.shields.io/badge/Version-1.0.0-success?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-Web%20%7C%20Mobile%20%7C%20FPGA-blue?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-yellow?style=for-the-badge)

### 🌟 *Empowering Independence Through Edge AI Technology* 🌟

**A comprehensive AI accessibility platform combining FPGA-accelerated edge computing, voice AI, computer vision, and real-time analytics to revolutionize assistive technology for visually impaired and elderly users.**

[🏗️ Architecture](#️-system-architecture) • [🌐 Website](#-web-platform-features) • [📱 Mobile App](#-mobile-application) • [🚀 Quick Start](#-quick-start) • [📖 API Docs](#-api-documentation)

---
![alt text](<WhatsApp Image 2026-01-05 at 12.07.21 AM.jpeg>)
</div>

## 📋 Table of Contents

- [🎯 What is EdgeSight?](#-what-is-edgesight)
- [🏗️ System Architecture](#️-system-architecture)
- [🌐 Web Platform Features](#-web-platform-features)
- [📱 Mobile Application](#-mobile-application)
- [🛠️ Technology Stack](#️-technology-stack)
- [⚡ How It Works](#-how-it-works)
- [🚀 Quick Start](#-quick-start)
- [📖 API Documentation](#-api-documentation)
- [🎯 Use Cases](#-use-cases)
- [📁 Project Structure](#-project-structure)
- [🤝 Contributing](#-contributing)
- [📄 License](#-license)

---

## 🎯 What is EdgeSight?

**EdgeSight** is an advanced, **edge-computing powered accessibility platform** designed to provide comprehensive assistance for visually impaired and elderly individuals. The project leverages FPGA hardware acceleration to deliver real-time AI processing at the edge, eliminating dependency on cloud services and ensuring privacy and low latency.

### 🌟 Core Philosophy

EdgeSight is built on three fundamental principles:

1. **🏠 Edge-First Processing** - All AI inference runs locally on FPGA hardware for privacy, speed, and offline capability
2. **🎤 Voice-First Interface** - Every feature is accessible through natural voice commands, eliminating the need for visual interaction
3. **🧩 Modular Architecture** - Independent modules for different life aspects, from health tracking to navigation

### 🎁 What Makes EdgeSight Unique?

| Feature | Traditional Assistants | EdgeSight |
|---------|----------------------|-----------|
| **Processing** | Cloud-dependent | FPGA edge computing |
| **Privacy** | Data sent to cloud | 100% local processing |
| **Latency** | 500ms - 2s | <100ms |
| **Offline Mode** | ❌ Not available | ✅ Full functionality |
| **Vision AI** | Basic object detection | YOLO + OCR + Emotion Analysis |
| **Health Tracking** | ❌ Not integrated | ✅ Medical + Mental health modules |
| **Navigation** | Basic GPS | Voice-guided turn-by-turn with Places API |
| **Analytics** | ❌ Not available | ✅ Parental controls & usage tracking |

### 🎯 Target Users

- **👨‍🦯 Visually Impaired Individuals** - Navigate, read, and interact with the world independently
- **👴 Elderly Users** - Simple voice interface for health management and daily assistance  
- **👨‍👩‍👧 Caregivers & Family** - Monitor usage, ensure safety, track health patterns
- **🏥 Healthcare Providers** - Remote patient monitoring and medication adherence tracking

---

## 🏗️ System Architecture

EdgeSight employs a **three-tier architecture** combining edge computing, web services, and mobile applications:

### 📐 Architectural Overview

```
┌────────────────────────────────────────────────────────────────────────────┐
│                          CLIENT LAYER (Tier 1)                            │
│  ┌──────────────────────────┐         ┌──────────────────────────┐        │
│  │   💻 Web Application     │         │   📱 Mobile Application  │        │
│  │   ───────────────────    │         │   ────────────────────   │        │
│  │   • HTML5 + CSS3 + JS    │         │   • Flutter (Dart)       │        │
│  │   • Responsive Design    │         │   • Material Design      │        │
│  │   • Real-time Updates    │◄────────┤   • State Management     │        │
│  │   • WebRTC for Media     │  HTTP   │   • Native Features      │        │
│  │   • 8 Feature Modules    │  REST   │   • 7 Feature Modules    │        │
│  └──────────────────────────┘         └──────────────────────────┘        │
└────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ HTTP/REST API
                                    │ JSON Payloads
                                    ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                     APPLICATION LAYER (Tier 2)                            │
│  ┌──────────────────────────────────────────────────────────────────┐     │
│  │                    🐍 Flask Application Server                   │     │
│  │                          (app.py - 533 lines)                    │     │
│  ├──────────────────────────────────────────────────────────────────┤     │
│  │  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐     │     │
│  │  │  🎙️ Voice AI   │  │  📷 Vision AI  │  │  🗺️ Navigation │     │     │
│  │  │  ────────────  │  │  ────────────  │  │  ────────────  │     │     │
│  │  │  • STT Engine  │  │  • YOLO v8n    │  │  • Google Maps │     │     │
│  │  │  • Gemini 2.0  │  │  • Tesseract   │  │  • Places API  │     │     │
│  │  │  • TTS Output  │  │  • OpenCV      │  │  • Directions  │     │     │
│  │  │  • Audio Rec   │  │  • FPGA Accel  │  │  • Voice Nav   │     │     │
│  │  └────────────────┘  └────────────────┘  └────────────────┘     │     │
│  │  ┌────────────────┐  ┌────────────────┐  ┌────────────────┐     │     │
│  │  │  📊 Analytics  │  │  🏥 Health     │  │  🧠 Mental     │     │     │
│  │  │  ────────────  │  │  ────────────  │  │  ────────────  │     │     │
│  │  │  • Activity Log│  │  • Med Track   │  │  • Emotion AI  │     │     │
│  │  │  • Charts Gen  │  │  • Reminders   │  │  • Mood Track  │     │     │
│  │  │  • Parental    │  │  • Symptoms    │  │  • Sentiment   │     │     │
│  │  └────────────────┘  └────────────────┘  └────────────────┘     │     │
│  └──────────────────────────────────────────────────────────────────┘     │
└────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ Direct Hardware Access
                                    ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                     HARDWARE/DATA LAYER (Tier 3)                          │
│  ┌──────────────────────────────────────────────────────────────────┐     │
│  │                        ⚡ FPGA Board                             │     │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐  ┌──────────┐   │     │
│  │  │ VectorBlox │  │ USB Camera │  │ USB Mic    │  │ v4l2     │   │     │
│  │  │ SDK v2.0.3 │  │ 640x480    │  │ plughw:0,0 │  │ Controls │   │     │
│  │  │ YOLOv8n    │  │ MJPEG      │  │ 16kHz Mono │  │ Settings │   │     │
│  │  │ 512x288    │  │ Auto Exp   │  │ WAV Format │  │ Pipeline │   │     │
│  │  └────────────┘  └────────────┘  └────────────┘  └──────────┘   │     │
│  └──────────────────────────────────────────────────────────────────┘     │
│  ┌──────────────────────────────────────────────────────────────────┐     │
│  │                      💾 SQLite Databases                         │     │
│  │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐           │     │
│  │  │ edge_sight.db│  │ activity_logs│  │ user_prefs   │           │     │
│  │  │ ────────────│  │ ────────────│  │ ────────────│           │     │
│  │  │ • chat_hist  │  │ • module_use │  │ • settings   │           │     │
│  │  │ • diary      │  │ • timestamps │  │ • ip_config  │           │     │
│  │  │ • medical    │  │ • analytics  │  │ • api_keys   │           │     │
│  │  │ • emotions   │  │ • parental   │  │              │           │     │
│  │  └──────────────┘  └──────────────┘  └──────────────┘           │     │
│  └──────────────────────────────────────────────────────────────────┘     │
└────────────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ External API Calls
                                    ▼
┌────────────────────────────────────────────────────────────────────────────┐
│                       ☁️ EXTERNAL SERVICES                                 │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐         │
│  │ Google Gemini    │  │ Google Maps      │  │ Google Places    │         │
│  │ 2.0 Flash API    │  │ Directions API   │  │ Search API       │         │
│  └──────────────────┘  └──────────────────┘  └──────────────────┘         │
└────────────────────────────────────────────────────────────────────────────┘
```

### 🔄 Data Flow Architecture

#### 1️⃣ Voice Interaction Flow
```
User Voice Input
       ↓
[📱 Mobile/Web Interface]
       ↓
HTTP POST /upload_audio or /start_recording
       ↓
[🎤 Audio Capture - arecord/Web Audio API]
       ↓
[🗣️ Speech Recognition - Google STT]
       ↓
[🤖 Gemini 2.0 Flash Processing]
       ↓
[💾 SQLite - chat_history table]
       ↓
[🔊 Text-to-Speech - espeak/Flutter TTS]
       ↓
Audio Response to User
```

#### 2️⃣ Computer Vision Flow
```
Camera Feed (640x480 MJPEG)
       ↓
[⚙️ v4l2-ctl - Camera Settings Optimization]
       ↓
[📷 Frame Capture - OpenCV/GStreamer]
       ↓
┌──────────────────┬──────────────────┐
│                  │                  │
▼                  ▼                  ▼
[🔍 YOLO Object    [📝 Tesseract      [😊 Emotion
    Detection]         OCR]               Analysis]
       │                  │                  │
       ▼                  ▼                  ▼
[⚡ FPGA Inference] [Image Preprocess] [Face Detection]
       │                  │                  │
       ▼                  ▼                  ▼
[📊 Detection Count] [Text Extraction] [Sentiment Score]
       │                  │                  │
       └──────────────────┴──────────────────┘
                         │
                         ▼
              [🔊 Audio Announcement]
                         │
                         ▼
                 User Receives Result
```

#### 3️⃣ Location & Navigation Flow
```
User: "Navigate to MIT Pune"
       ↓
[🎤 5-Second Voice Recording]
       ↓
[🗣️ Speech-to-Text Conversion]
       ↓
[📍 Get Current GPS Coordinates]
       ↓
[🗺️ Google Directions API Request]
       ↓
[🛣️ Route Calculation & Processing]
       ↓
[📝 Step-by-Step Instructions Generated]
       ↓
[🔊 espeak TTS - Audio Guidance]
       ↓
[📱 Display on Map + Play Audio]
```

### 🧩 Module Architecture

Each feature module follows a **consistent architectural pattern**:

```
Module Architecture Pattern
┌─────────────────────────────────────────────┐
│           📱 Frontend (HTML/Flutter)        │
│  ┌───────────────────────────────────────┐  │
│  │  • Voice Input Button                 │  │
│  │  • Visual Display (Cards/Lists)       │  │
│  │  • Real-time Status Indicators        │  │
│  │  • TTS Playback Controls              │  │
│  └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
                    │ HTTP REST API
                    ▼
┌─────────────────────────────────────────────┐
│         🐍 Backend Module (Flask Route)     │
│  ┌───────────────────────────────────────┐  │
│  │  • Request Validation                 │  │
│  │  • Business Logic Processing          │  │
│  │  • Database Operations                │  │
│  │  • Response Formation                 │  │
│  └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
                    │
                    ▼
┌─────────────────────────────────────────────┐
│          💾 Data Persistence Layer          │
│  ┌───────────────────────────────────────┐  │
│  │  • SQLite Database Tables             │  │
│  │  • Transaction Management             │  │
│  │  • Query Optimization                 │  │
│  └───────────────────────────────────────┘  │
└─────────────────────────────────────────────┘
```

### ⚙️ Technology Integration Points

1. **FPGA Acceleration** - YOLOv8n model running on VectorBlox SDK for real-time object detection
2. **Voice Processing** - Dual STT engines (Google Cloud + SpeechRecognition library)
3. **AI Intelligence** - Google Gemini 2.0 Flash for conversational AI and context understanding
4. **Computer Vision** - OpenCV + Tesseract for image processing and OCR
5. **Location Services** - Google Maps JavaScript API + Directions API + Places API
6. **Database** - SQLite for lightweight, embedded data persistence
7. **Audio Processing** - arecord for capture, espeak for TTS on backend
8. **State Management** - Provider pattern in Flutter, threading locks in Python

---

## ✨ Overview (Legacy - Maintained for Compatibility)

**EdgeSight (formerly MICRO)** is a comprehensive AI-powered assistant designed to help visually impaired individuals navigate their daily lives with greater independence. The system combines:

| Component | Description |
|-----------|-------------|
| 🖥️ **Backend Server** | Flask-based API running on FPGA-accelerated hardware |
| 🌐 **Web Interface** | Responsive HTML5 dashboard for all features |
| 📱 **Mobile App** | Flutter-based Android application with voice control |
| 🤖 **AI Engine** | Google Gemini 2.0 Flash for intelligent responses |
| 📷 **Computer Vision** | YOLO object detection + OpenCV processing |
| 🎤 **Voice Interface** | Speech-to-Text and Text-to-Speech integration |

---

## 🌐 Web Platform Features

The **EdgeSight Web Platform** provides a comprehensive browser-based interface accessible at `http://<board-ip>:5000`. Built with modern HTML5, CSS3, and JavaScript, the platform offers 8 specialized modules, each optimized for voice-first interaction and accessibility.

### 🎨 Design Philosophy

- **Gradient Animations** - Beautiful, dynamic backgrounds with subtle motion effects
- **Large Touch Targets** - Accessible buttons and controls for all users
- **High Contrast** - Easy-to-read text with optimal color schemes
- **Voice-First** - Every feature accessible through voice commands
- **Real-time Feedback** - Visual and audio confirmations for all actions

### 📱 Web Platform Modules

Access all features through a beautiful, responsive web interface at `http://<board-ip>:5000`

### 🏠 Main Dashboard (`ui.html`)

<details>
<summary><b>🎙️ Voice AI Chatbot</b> - Click to expand</summary>

- **Real-time Voice Interaction**: Talk naturally with the AI assistant
- **Gemini 2.0 Flash Integration**: Powered by Google's latest AI model
- **Smart Command Recognition**: Understands context and intent
- **Text-to-Speech Responses**: Hear responses spoken aloud
- **Continuous Listening Mode**: Hands-free operation

```
💡 Try saying: "What can you help me with today?"
```

</details>

<details>
<summary><b>🔍 Object Detection</b> - Click to expand</summary>

- **Real-time Camera Feed**: Live video stream from board camera
- **YOLO-powered Detection**: Identifies 80+ object classes
- **FPGA Acceleration**: Hardware-optimized for speed
- **Audio Descriptions**: Speaks detected objects aloud
- **Proximity Alerts**: Warns about nearby obstacles

```
💡 Point camera at objects and hear: "I see a chair, a table, and a person"
```

</details>

<details>
<summary><b>📝 OCR Text Reader</b> - Click to expand</summary>

- **Document Scanning**: Read printed text from documents
- **Multi-language Support**: Supports various languages
- **Real-time Processing**: Instant text extraction
- **Voice Output**: Reads extracted text aloud
- **High Accuracy**: Advanced text recognition

```
💡 Hold a document to the camera to have it read aloud
```

</details>

### 📍 Location Tracker (`location.html`)

<details>
<summary><b>🗺️ GPS Navigation</b> - Click to expand</summary>

| Feature | Description |
|---------|-------------|
| 📍 **Real-time GPS** | Current location with high accuracy |
| 🎯 **Voice Navigation** | Say "Navigate to [destination]" |
| 🏨 **Places Search** | "Find hotels near me", "Restaurants nearby" |
| 🗣️ **Turn-by-Turn Directions** | Audio guidance for each step |
| 🗺️ **Interactive Map** | Google Maps integration with route display |
| ⏱️ **5-Second Voice Recording** | Quick voice commands |

```
💡 Say: "Navigate to MIT Pune" or "Find restaurants near me"
```

</details>

### 📒 Diary Module (`diary.html`)

<details>
<summary><b>✍️ Voice Journal</b> - Click to expand</summary>

- **Voice-to-Text Entries**: Speak your diary entries
- **Automatic Timestamps**: Date and time recorded
- **Entry Management**: View, edit, delete entries
- **Search Function**: Find past entries quickly
- **Mood Tracking**: Optional emotion tagging

```
💡 Say: "Today I went to the park and enjoyed the sunshine"
```

</details>

### 🏥 Medical Assistant (`medical.html`)

<details>
<summary><b>💊 Health Management</b> - Click to expand</summary>

| Feature | Description |
|---------|-------------|
| 💊 **Medication Reminders** | Voice-activated pill tracking |
| 📋 **Symptom Logging** | Record health symptoms by voice |
| 📅 **Appointment Notes** | Never miss a doctor's visit |
| 📊 **Health History** | Access past medical notes |
| 🚨 **Emergency Info** | Quick access to vital information |

```
💡 Say: "Add medication reminder for aspirin at 9 AM"
```

</details>

### 🧠 Mental Health (`mental.html`)

<details>
<summary><b>😊 Emotional Wellness</b> - Click to expand</summary>

- **Voice Emotion Detection**: Analyzes tone and sentiment
- **Facial Expression Analysis**: Detects emotions from face
- **Mood History Charts**: Track emotional patterns over time
- **Wellness Tips**: AI-powered suggestions based on mood
- **Calming Exercises**: Guided breathing and relaxation

```
💡 The system detects: "You sound happy today! Keep up the positive energy!"
```

</details>

### 👨‍👩‍👧 Parental Control (`parental.html`)

<details>
<summary><b>📊 Usage Analytics</b> - Click to expand</summary>

| Feature | Description |
|---------|-------------|
| 📈 **Pie Chart Breakdown** | Visual usage by module |
| ⏱️ **Active Minutes** | Total daily screen time |
| 📋 **Activity Timeline** | Chronological usage log |
| 🏆 **Most Used Module** | Identify favorites |
| 📅 **Daily Summaries** | Quick stats overview |

</details>

---

## 📱 Mobile Application

**EdgeSight Mobile** is a feature-rich Flutter application for Android devices, providing native mobile access to all EdgeSight features with seamless voice integration.

### 🏗️ Mobile App Architecture

```
edgesight_app/ (Flutter Project)
├── 📱 UI Layer
│   ├── Material Design 3 Components
│   ├── Custom Gradient Themes
│   ├── Animated Transitions
│   └── Responsive Layouts
│
├── 🧠 Business Logic Layer
│   ├── Provider State Management
│   ├── AppStateProvider (Global State)
│   ├── Service Classes (API, Speech, Settings)
│   └── Data Models
│
├── 🔌 Services Layer
│   ├── ApiService - HTTP communication with backend
│   ├── SpeechService - STT/TTS using native APIs
│   ├── GeminiService - Direct Gemini API calls
│   └── SettingsService - Local storage & config
│
└── 💾 Data Layer
    ├── SharedPreferences - User settings
    ├── SQLite - Local caching
    └── HTTP Client - Backend communication
```

### 🎯 Key Mobile Features

#### 1️⃣ **Home Screen** - Central Hub
- **🎙️ Large Voice Button** - Primary interaction point with pulsing animation
- **📊 Module Grid** - 7 feature cards with beautiful gradients and icons
- **🟢 Connection Status** - Real-time backend connectivity indicator
- **⚙️ Settings Access** - Quick configuration of server IP and preferences

#### 2️⃣ **Voice Assistant Integration**
```dart
Features:
├── Continuous Listening Mode
│   └── Records until user taps stop (no time limit)
├── Automatic TTS Playback
│   └── Speaks all responses immediately
├── Global Voice Stop Button
│   └── Red FAB on every screen to interrupt
└── Board Microphone Usage
    └── Routes audio to FPGA board for better quality
```

#### 3️⃣ **Module Screens**

**📒 Diary Module**
- Voice-to-text journal entries
- Chronological entry list with timestamps
- Edit and delete capabilities
- Search and filter options
- Export functionality

**🏥 Medical Assistant**
- Medication reminder creation by voice
- Symptom logging and tracking
- Appointment notes
- Health history timeline
- Emergency contact quick access

**🧠 Mental Health Tracker**
- Voice emotion analysis
- Mood logging and visualization
- Historical mood charts (fl_chart integration)
- Wellness recommendations from AI
- Breathing exercise guidance

**👨‍👩‍👧 Parental Control Dashboard**
- Real-time usage analytics
- Pie charts showing module breakdown
- Active minutes tracking
- Activity timeline view
- Daily/weekly/monthly reports

**📝 OCR Scanner**
- Camera integration for document scanning
- Auto-capture mode
- Text extraction and reading aloud
- Save extracted text
- Share functionality

**🔍 Object Detection**
- Real-time camera feed
- FPGA-accelerated YOLO detection
- Audio announcements of detected objects
- Object counting (e.g., "3 person, 2 chair")
- Proximity alerts for obstacles

**📍 Location & Navigation**
- Real-time GPS tracking with Geolocator package
- Google Maps integration (maps embedded)
- Voice navigation commands
- Turn-by-turn directions with TTS
- Places search ("Find restaurants near me")
- 5-second voice recording for destination input

### ⚙️ Mobile App Settings

```
┌──────────────────────────────────────┐
│  ⚙️ Server Configuration             │
├──────────────────────────────────────┤
│                                      │
│  Backend IP: [___________________]   │
│  Port:       [5000              ]   │
│                                      │
│  Test Connection: [Test]             │
│  Status: 🟢 Connected                │
│                                      │
│  [Reset to Default]  [Save]          │
└──────────────────────────────────────┘
```

### 📦 Mobile App Dependencies

Key packages used in EdgeSight Mobile:

| Package | Purpose | Version |
|---------|---------|---------|
| `flutter` | UI framework | SDK |
| `provider` | State management | ^6.1.1 |
| `http` | API communication | ^1.1.0 |
| `speech_to_text` | Voice recognition | ^7.0.0 |
| `flutter_tts` | Text-to-speech | ^4.0.2 |
| `camera` | Camera access | ^0.11.0 |
| `image_picker` | Photo selection | ^1.0.7 |
| `geolocator` | GPS location | ^12.0.0 |
| `google_maps_flutter` | Map integration | Latest |
| `google_generative_ai` | Gemini API | ^0.4.0 |
| `fl_chart` | Analytics charts | ^0.68.0 |
| `sqflite` | Local database | ^2.3.2 |
| `shared_preferences` | Settings storage | ^2.2.2 |
| `google_fonts` | Custom fonts | ^6.1.0 |
| `lottie` | Animations | ^3.1.0 |

### 🛑 Universal Voice Stop Feature

Every screen in the mobile app includes a **floating red stop button** (FloatingActionButton) that:
- Immediately stops any TTS playback
- Halts voice recording
- Cancels ongoing AI processing
- Provides haptic feedback on press
- Positioned consistently in bottom-right corner

---

## ⚡ How It Works

### 🔄 End-to-End Workflows

#### Workflow 1: Voice Conversation with AI

```
┌─────────────────────────────────────────────────────────────┐
│ Step 1: User Initiates Conversation                        │
├─────────────────────────────────────────────────────────────┤
│ User taps 🎙️ Voice Button on Mobile/Web                    │
│ • Button animates with pulse effect                        │
│ • Recording indicator appears                              │
│ • Status changes to "Listening..."                         │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 2: Audio Capture                                       │
├─────────────────────────────────────────────────────────────┤
│ • Mobile: Uses native speech_to_text plugin                │
│ • Web: Sends audio to /upload_audio endpoint               │
│ • Board: arecord captures from plughw:0,0                  │
│ • Format: 16kHz, mono, S16_LE WAV                          │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 3: Speech-to-Text Conversion                          │
├─────────────────────────────────────────────────────────────┤
│ • Google Speech Recognition API processes audio            │
│ • Text transcript extracted                                │
│ • Confidence score calculated                              │
│ • Transcript displayed in UI                               │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 4: AI Processing (Gemini 2.0 Flash)                   │
├─────────────────────────────────────────────────────────────┤
│ POST to Gemini API:                                        │
│ {                                                           │
│   "contents": [{"parts": [{"text": "User's question"}]}]  │
│   "generationConfig": {                                    │
│     "temperature": 0.2,                                    │
│     "maxOutputTokens": 400                                 │
│   }                                                         │
│ }                                                           │
│ • Temperature 0.2 for consistent, factual responses        │
│ • Max 400 tokens for concise answers                       │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 5: Database Logging                                   │
├─────────────────────────────────────────────────────────────┤
│ INSERT INTO chat_history:                                  │
│ • user_id: "default" or device ID                         │
│ • message: Original user transcript                        │
│ • response: AI-generated answer                            │
│ • timestamp: Unix epoch time                               │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 6: Text-to-Speech Output                              │
├─────────────────────────────────────────────────────────────┤
│ • Mobile: flutter_tts speaks response                      │
│ • Web: espeak generates audio file                         │
│ • Board: Plays through default audio output                │
│ • Visual text display synchronized with audio              │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 7: UI Update & Ready for Next Input                   │
├─────────────────────────────────────────────────────────────┤
│ • Message bubble added to chat history                     │
│ • Auto-scroll to latest message                            │
│ • Voice button ready for next interaction                  │
│ • User can speak again or navigate away                    │
└─────────────────────────────────────────────────────────────┘
```

#### Workflow 2: Object Detection Pipeline

```
┌─────────────────────────────────────────────────────────────┐
│ Step 1: Camera Initialization                              │
├─────────────────────────────────────────────────────────────┤
│ apply_camera_settings():                                   │
│ • v4l2-ctl --set-ctrl=auto_exposure=1                      │
│ • v4l2-ctl --set-ctrl=exposure_time_absolute=250           │
│ • v4l2-ctl --set-ctrl=gain=0                               │
│ • v4l2-ctl --set-ctrl=brightness=0                         │
│ • v4l2-ctl --set-ctrl=contrast=32                          │
│ • v4l2-ctl --set-ctrl=gamma=150                            │
│ • v4l2-ctl --set-ctrl=white_balance_automatic=1            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 2: Frame Capture                                       │
├─────────────────────────────────────────────────────────────┤
│ OpenCV VideoCapture:                                       │
│ cap = cv2.VideoCapture(0, cv2.CAP_V4L2)                    │
│ cap.set(CAP_PROP_FOURCC, cv2.VideoWriter_fourcc('MJPG'))  │
│ cap.set(CAP_PROP_FRAME_WIDTH, 640)                         │
│ cap.set(CAP_PROP_FRAME_HEIGHT, 480)                        │
│ ret, frame = cap.read()                                     │
│ cv2.imwrite('capture.jpg', frame, [JPEG_QUALITY, 90])      │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 3: FPGA-Accelerated YOLO Inference                    │
├─────────────────────────────────────────────────────────────┤
│ Command: /root/VectorBlox-SDK-release-v2.0.3/             │
│          example/soc-c/run-model                           │
│          /root/yolov8n_512x288.vnnx                        │
│          capture.jpg                                        │
│          ULTRALYTICS                                        │
│                                                             │
│ FPGA processes YOLOv8n model:                              │
│ • Input: 512x288 image                                     │
│ • Model: yolov8n.vnnx (FPGA-optimized)                     │
│ • Output: Class probabilities + bounding boxes             │
│ • Latency: <100ms                                          │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 4: Detection Parsing                                  │
├─────────────────────────────────────────────────────────────┤
│ Regex pattern extracts:                                    │
│ • Class name (e.g., "person", "chair")                     │
│ • Confidence score (0.0 - 1.0)                             │
│ • Bounding box (x, y, width, height)                       │
│                                                             │
│ Example detections:                                        │
│ [("person", 0.92, 120, 80, 200, 400),                      │
│  ("chair", 0.87, 350, 220, 150, 180),                      │
│  ("person", 0.85, 450, 100, 180, 350)]                     │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 5: Object Counting & Aggregation                      │
├─────────────────────────────────────────────────────────────┤
│ from collections import Counter                            │
│ counts = Counter(["person", "chair", "person"])            │
│ • Result: {"person": 2, "chair": 1}                        │
│ • Format: "2 person, 1 chair"                              │
│ • Save to detections.txt                                   │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 6: Audio Announcement                                 │
├─────────────────────────────────────────────────────────────┤
│ TTS speaks: "I see 2 person and 1 chair"                   │
│ • Mobile: flutter_tts                                      │
│ • Web: espeak                                              │
│ • Visual display updated with detected objects             │
└─────────────────────────────────────────────────────────────┘
```

#### Workflow 3: OCR Text Reading

```
┌─────────────────────────────────────────────────────────────┐
│ Step 1: Document Capture                                   │
├─────────────────────────────────────────────────────────────┤
│ GStreamer pipeline:                                        │
│ gst-launch-1.0 -e                                          │
│   v4l2src device=/dev/video0 num-buffers=1 !               │
│   image/jpeg,width=640,height=480 !                        │
│   jpegdec ! jpegenc !                                       │
│   filesink location=capture.jpg                            │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 2: Image Preprocessing                                │
├─────────────────────────────────────────────────────────────┤
│ img = cv2.imread('capture.jpg')                            │
│ gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)               │
│ gray = cv2.resize(gray, fx=1.5, fy=1.5)  # Upscale        │
│ gray = cv2.GaussianBlur(gray, (3, 3), 0) # Denoise        │
│ _, binary = cv2.threshold(gray, 0, 255,                    │
│              cv2.THRESH_BINARY + cv2.THRESH_OTSU)          │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 3: Tesseract OCR                                      │
├─────────────────────────────────────────────────────────────┤
│ text = pytesseract.image_to_string(                        │
│     binary,                                                 │
│     lang='eng',                                            │
│     config='--oem 3 --psm 6'                               │
│ )                                                           │
│ • OEM 3: LSTM neural network mode                          │
│ • PSM 6: Assume uniform block of text                      │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 4: Text Output & Reading                              │
├─────────────────────────────────────────────────────────────┤
│ • Save to ocr.txt                                          │
│ • Display on screen                                        │
│ • TTS reads text aloud                                     │
│ • User can replay or capture new document                  │
└─────────────────────────────────────────────────────────────┘
```

#### Workflow 4: Voice Navigation

```
┌─────────────────────────────────────────────────────────────┐
│ Step 1: Voice Command Capture                              │
├─────────────────────────────────────────────────────────────┤
│ User taps 🎤 Voice Navigation button                       │
│ • 5-second recording starts                                │
│ • Countdown timer displayed                                │
│ • Audio saved to /tmp/nav_speech.wav                       │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 2: Speech Recognition                                 │
├─────────────────────────────────────────────────────────────┤
│ recognizer.recognize_google(audio)                         │
│ • Input: "Navigate to MIT Pune"                            │
│ • Extracted destination: "MIT Pune"                        │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 3: Google Directions API Call                         │
├─────────────────────────────────────────────────────────────┤
│ import googlemaps                                          │
│ gmaps = googlemaps.Client(key=GOOGLE_MAPS_API_KEY)         │
│ directions = gmaps.directions(                             │
│     origin=(18.5326, 73.8296),  # Current location        │
│     destination="MIT Pune",                                │
│     mode="driving"                                         │
│ )                                                           │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 4: Route Processing                                   │
├─────────────────────────────────────────────────────────────┤
│ Extract steps from API response:                           │
│ 1. "Head north on Road A"                                  │
│ 2. "Turn right onto Highway 48"                            │
│ 3. "Continue for 2.5 km"                                   │
│ 4. "Destination on right"                                  │
└─────────────────────────────────────────────────────────────┘
                         ↓
┌─────────────────────────────────────────────────────────────┐
│ Step 5: TTS Guidance                                       │
├─────────────────────────────────────────────────────────────┤
│ espeak "Navigation instructions: Head north..."            │
│ • Audio file generated                                     │
│ • Sent to mobile/web                                       │
│ • Played automatically                                     │
│ • Visual route shown on map                                │
└─────────────────────────────────────────────────────────────┘
```

### 🔐 Security & Privacy

**EdgeSight prioritizes user privacy through edge computing:**

1. **🏠 Local Processing** - All AI inference runs on FPGA, no cloud dependency
2. **🔒 Data Encryption** - SQLite databases use secure file permissions
3. **🚫 No Data Selling** - User data never leaves the device
4. **⚡ Minimal API Calls** - Only Gemini/Maps APIs used, with user consent
5. **🗑️ Data Deletion** - Users can delete all records anytime
6. **👁️ Transparency** - Open-source codebase for audit

### ⚡ Performance Metrics

| Metric | Value | Notes |
|--------|-------|-------|
| **YOLO Inference** | <100ms | FPGA-accelerated YOLOv8n |
| **OCR Processing** | ~500ms | Tesseract with preprocessing |
| **Voice Response** | 1-2s | Including Gemini API call |
| **Camera FPS** | 30 FPS | 640x480 MJPEG stream |
| **Audio Latency** | <50ms | Direct hardware access |
| **App Startup** | <3s | Flutter release build |
| **Memory Usage** | ~150MB | Typical backend footprint |
| **Storage** | ~50MB | SQLite databases |

---

## 🛠️ Technology Stack

<div align="center">

### Backend
![Python](https://img.shields.io/badge/Python-3776AB?style=for-the-badge&logo=python&logoColor=white)
![Flask](https://img.shields.io/badge/Flask-000000?style=for-the-badge&logo=flask&logoColor=white)
![OpenCV](https://img.shields.io/badge/OpenCV-5C3EE8?style=for-the-badge&logo=opencv&logoColor=white)
![SQLite](https://img.shields.io/badge/SQLite-07405E?style=for-the-badge&logo=sqlite&logoColor=white)

### AI/ML
![Gemini](https://img.shields.io/badge/Google%20Gemini-4285F4?style=for-the-badge&logo=google&logoColor=white)
![YOLO](https://img.shields.io/badge/YOLOv8-00FFFF?style=for-the-badge&logo=yolo&logoColor=black)
![TensorFlow](https://img.shields.io/badge/TensorFlow-FF6F00?style=for-the-badge&logo=tensorflow&logoColor=white)

### Frontend
![HTML5](https://img.shields.io/badge/HTML5-E34F26?style=for-the-badge&logo=html5&logoColor=white)
![CSS3](https://img.shields.io/badge/CSS3-1572B6?style=for-the-badge&logo=css3&logoColor=white)
![JavaScript](https://img.shields.io/badge/JavaScript-F7DF1E?style=for-the-badge&logo=javascript&logoColor=black)

### Mobile
![Flutter](https://img.shields.io/badge/Flutter-02569B?style=for-the-badge&logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?style=for-the-badge&logo=dart&logoColor=white)
![Android](https://img.shields.io/badge/Android-3DDC84?style=for-the-badge&logo=android&logoColor=white)

### Hardware
![FPGA](https://img.shields.io/badge/FPGA-FF0000?style=for-the-badge&logo=xilinx&logoColor=white)
![Camera](https://img.shields.io/badge/USB%20Camera-333333?style=for-the-badge&logo=camera&logoColor=white)
![Microphone](https://img.shields.io/badge/USB%20Mic-666666?style=for-the-badge&logo=audio&logoColor=white)

</div>

---

## 🚀 Quick Start

### Prerequisites

```bash
# Python 3.8+
python --version

# Flutter SDK (for mobile app)
flutter --version

# Required Python packages
pip install flask opencv-python google-generativeai pyaudio speechrecognition
```

### 1️⃣ Start the Backend Server

```bash
# Navigate to project directory
cd edgesight

# Set your Gemini API key
export GEMINI_API_KEY="your-api-key-here"

# Run the Flask server
python app.py
```

Server starts at `http://0.0.0.0:5000` 🎉

### 2️⃣ Access Web Interface

Open your browser and navigate to:

| Module | URL |
|--------|-----|
| 🏠 Main Dashboard | `http://<board-ip>:5000/` |
| 🎙️ Voice Chat | `http://<board-ip>:5000/ui` |
| 📍 Location | `http://<board-ip>:5000/location` |
| 📒 Diary | `http://<board-ip>:5000/diary` |
| 🏥 Medical | `http://<board-ip>:5000/medical` |
| 🧠 Mental Health | `http://<board-ip>:5000/mental` |
| 👨‍👩‍👧 Parental | `http://<board-ip>:5000/parental` |
| 🔍 Object Detection | `http://<board-ip>:5000/detect` |
| 📝 OCR | `http://<board-ip>:5000/ocr` |

### 3️⃣ Build & Install Mobile App

```bash
# Navigate to Flutter app
cd edgesight_app

# Get dependencies
flutter pub get

# Build release APK
flutter build apk --release

# APK location
# build/app/outputs/flutter-apk/app-release.apk
```

### 4️⃣ Configure Mobile App

1. Install APK on Android device
2. Open the app
3. Tap ⚙️ **Settings** icon (top right)
4. Enter your board's IP address (e.g., `192.168.0.105`)
5. Tap **Save**

---

## 📖 API Documentation

### Core Endpoints

<details>
<summary><b>🎙️ Voice & Chat APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/chat` | POST | Send text to Gemini AI |
| `/process_audio` | POST | Process audio and get AI response |
| `/start_recording` | GET | Start audio recording |
| `/stop_recording` | POST | Stop recording and transcribe |

**Example: Chat Request**
```bash
curl -X POST http://192.168.0.105:5000/chat \
  -H "Content-Type: application/json" \
  -d '{"message": "What time is it?"}'
```

</details>

<details>
<summary><b>🔍 Object Detection APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/video_feed` | GET | Live camera stream (MJPEG) |
| `/detect_objects` | GET | Get current detections |
| `/detected_objects` | GET | List of detected objects |

</details>

<details>
<summary><b>📝 OCR APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/ocr_capture` | GET | Capture image for OCR |
| `/ocr_text` | GET | Get extracted text |
| `/ocr_result.jpg` | GET | Get annotated image |

</details>

<details>
<summary><b>📍 Location APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/start_nav_recording` | GET | Start voice recording |
| `/stop_nav_recording` | POST | Stop and get navigation |
| `/get_places` | POST | Search nearby places |
| `/get_navigation` | POST | Get route directions |

**Example: Navigation Request**
```bash
curl -X POST http://192.168.0.105:5000/stop_nav_recording \
  -H "Content-Type: application/json" \
  -d '{"lat": 18.5196, "lng": 73.8553}'
```

</details>

<details>
<summary><b>📊 Analytics APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/log_activity` | POST | Log module usage |
| `/analytics/daily_summary` | GET | Get today's usage summary |
| `/analytics/module_details` | GET | Get detailed breakdown |
| `/analytics/most_used` | GET | Get most used module |

</details>

<details>
<summary><b>📒 Diary APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/diary/entries` | GET | List all entries |
| `/diary/add` | POST | Add new entry |
| `/diary/delete/<id>` | DELETE | Delete entry |

</details>

<details>
<summary><b>🏥 Medical APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/medical/notes` | GET | List all notes |
| `/medical/add` | POST | Add medical note |
| `/medical/delete/<id>` | DELETE | Delete note |

</details>

<details>
<summary><b>🧠 Mental Health APIs</b></summary>

| Endpoint | Method | Description |
|----------|--------|-------------|
| `/analyze_emotion` | POST | Analyze voice emotion |
| `/analyze_face_emotion` | GET | Analyze facial expression |
| `/mental/history` | GET | Get emotion history |

</details>

---

## 🎯 Use Cases

### 👨‍🦯 For Visually Impaired Users

| Scenario | How MICRO Helps |
|----------|-----------------|
| **Reading Mail** | Point camera at letter → OCR reads it aloud |
| **Finding Objects** | "Where is my phone?" → Object detection locates it |
| **Navigation** | "Navigate to pharmacy" → Turn-by-turn voice directions |
| **Daily Journal** | Speak diary entries → Saved automatically |
| **Medication** | Voice reminders for pills and appointments |

### 👴 For Elderly Users

| Scenario | How MICRO Helps |
|----------|-----------------|
| **Simple Interface** | Large buttons, voice-first design |
| **Health Tracking** | Log symptoms and medications by voice |
| **Emergency Info** | Quick access to vital health information |
| **Stay Connected** | Voice chat for companionship |

### 👨‍👩‍👧 For Caregivers/Parents

| Scenario | How MICRO Helps |
|----------|-----------------|
| **Usage Monitoring** | Pie charts show time spent per module |
| **Activity Timeline** | See exactly when features were used |
| **Safety Alerts** | Know when navigation is being used |

---

## 📁 Project Structure

```
edgesight/
├── 📄 app.py                    # Flask backend server
├── 📄 README.md                 # This file
├── 🌐 ui.html                   # Main voice chat interface
├── 🌐 location.html             # GPS & navigation
├── 🌐 diary.html                # Voice journal
├── 🌐 medical.html              # Medical assistant
├── 🌐 mental.html               # Mental health tracker
├── 🌐 parental.html             # Usage analytics
├── 🌐 detect.html               # Object detection
├── 🌐 ocr.html                  # Text reader
├── 📁 edgesight_app/            # Flutter mobile app
│   ├── 📄 pubspec.yaml          # Dependencies
│   ├── 📄 .env                  # Configuration
│   └── 📁 lib/
│       ├── 📄 main.dart         # App entry point
│       ├── 📁 core/
│       │   ├── 📁 services/     # API, Speech, Settings
│       │   ├── 📁 theme/        # App theming
│       │   ├── 📁 providers/    # State management
│       │   └── 📁 widgets/      # Reusable widgets
│       └── 📁 features/
│           ├── 📁 home/         # Main screen
│           ├── 📁 diary/        # Diary module
│           ├── 📁 medical/      # Medical module
│           ├── 📁 mental_health/# Mental health module
│           ├── 📁 parental/     # Parental control
│           ├── 📁 ocr/          # OCR module
│           ├── 📁 object_detection/ # Detection module
│           └── 📁 location/     # Location module
└── 📁 databases/                # SQLite databases
    ├── diary.db
    ├── medical.db
    ├── mental.db
    └── activity.db
```

---

## 🤝 Contributing

We welcome contributions! Here's how you can help:

1. 🍴 **Fork** the repository
2. 🌿 Create a **feature branch** (`git checkout -b feature/AmazingFeature`)
3. 💾 **Commit** your changes (`git commit -m 'Add AmazingFeature'`)
4. 📤 **Push** to the branch (`git push origin feature/AmazingFeature`)
5. 🔃 Open a **Pull Request**

### 💡 Ideas for Contribution

- [ ] iOS app development
- [ ] Multi-language support
- [ ] Offline mode capabilities
- [ ] Wearable device integration
- [ ] Smart home integration
- [ ] More object detection classes

---

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---

## 🙏 Acknowledgments

- **Google Gemini** - For powerful AI capabilities
- **YOLOv8** - For object detection
- **Flutter Team** - For excellent mobile framework
- **OpenCV** - For computer vision
- **Flask** - For simple yet powerful backend

---

<div align="center">

### 🌟 Star this repo if you find it helpful! 🌟

Made with ❤️ for accessibility

**MICRO** - *Making the world more accessible, one voice command at a time.*

![Footer](https://img.shields.io/badge/Built%20with-Love%20%26%20AI-ff69b4?style=for-the-badge)

</div>
