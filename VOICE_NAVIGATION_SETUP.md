# Voice Navigation Setup

## What's New
The location tracker now includes a **Voice Navigation System** with the following features:

### Features
- 🎤 **Voice Input**: Click the microphone button to record your destination (5 seconds)
- 🗺️ **Route Planning**: Get turn-by-turn directions from your current location to any destination
- 🔊 **Voice Guidance**: Hear the navigation instructions spoken aloud
- 📍 **Static Location**: Set to coordinates 18.5326°N, 73.8296°E (Pune, India)

### How It Works

#### Frontend (location.html)
1. Microphone button in top-left corner of the map
2. Click to start 5-second voice recording
3. Say your destination (e.g., "Tambaram Railway Station", "Central Station")
4. Navigation instructions appear at the bottom of the map
5. Audio playback of the route guidance

#### Backend (app.py)
1. **Speech-to-Text**: Converts your voice command to text using Google Speech Recognition
2. **Route Calculation**: Uses Google Maps Directions API to get the route
3. **Text-to-Speech**: Converts navigation instructions to audio using espeak
4. **Response**: Sends back route details and audio file

## Installation

### Required Python Package
```bash
pip install googlemaps
```

### System Requirements (Already installed)
- `espeak` for text-to-speech
- Microphone access in browser
- Internet connection for Google Maps API

## Usage

1. Open the location tracker page at `http://your-ip:5000/location`
2. The map will show your location at 18.5326°N, 73.8296°E
3. Click the 🎤 **Voice Navigation** button in the top-left
4. Grant microphone permission if prompted
5. Say your destination clearly (e.g., "Tambaram Railway Station")
6. Wait for processing
7. Route instructions will appear at the bottom of the map
8. Navigation audio will play automatically

## Example Destinations
- "Tambaram Railway Station"
- "Central Railway Station Chennai"
- "Mumbai Airport"
- "Pune Railway Station"
- Any landmark or address in India

## API Configuration

The system uses the Google Maps API key already configured in location.html:
```
AIzaSyCuSnIyiJnQs6RTrtsN7m_aSIOfP4RT_9U
```

This key is used for:
- Displaying the map
- Calculating navigation routes
- Getting turn-by-turn directions

## Troubleshooting

### No audio playback
- Check browser audio permissions
- Ensure espeak is installed on the system

### "Could not understand speech"
- Speak clearly during the 5-second recording
- Reduce background noise
- Try recording again

### "Could not find route"
- Ensure destination is specific enough
- Check internet connection
- Verify Google Maps API key is valid

### Microphone not working
- Grant microphone permission in browser settings
- Check if microphone is properly connected
- Try a different browser (Chrome/Edge recommended)

## Technical Details

### New Backend Endpoints

#### POST /voice_navigation
- Receives audio file and current coordinates
- Returns navigation route and audio URL

**Request:**
```
FormData:
  - audio: WAV file
  - lat: latitude
  - lng: longitude
```

**Response:**
```json
{
  "success": true,
  "transcript": "Destination name",
  "route": "Turn-by-turn instructions",
  "audio_url": "/nav_audio"
}
```

#### GET /nav_audio
- Serves the generated navigation audio file

### Navigation Flow
1. Browser records 5 seconds of audio
2. Audio sent to `/voice_navigation` endpoint
3. Backend converts speech to text
4. Backend queries Google Maps Directions API
5. Backend converts route to speech
6. Frontend displays and plays navigation

## Future Enhancements
- Real-time location tracking (GPS)
- Multiple transport modes (driving, walking, transit)
- Live traffic updates
- Alternative route suggestions
- Save favorite destinations
