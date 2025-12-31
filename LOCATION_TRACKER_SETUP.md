# 📍 Location Tracker Setup Guide

## Overview
The Location Tracker module provides real-time GPS tracking with Google Maps integration. It shows your board's current position on an interactive map with automatic updates every 5 seconds.

## Features
✅ Real-time GPS location tracking
✅ Google Maps hybrid view (satellite + labels)
✅ Live position updates every 5 seconds
✅ Accuracy circle visualization
✅ Speed and altitude monitoring
✅ Multiple location detection methods (GPS, IP fallback)

## Setup Instructions

### 1. Get Google Maps API Key

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select existing one
3. Enable **Maps JavaScript API**
4. Go to **Credentials** → **Create Credentials** → **API Key**
5. Copy your API key

### 2. Configure HTML File

Edit `location.html` and replace the placeholder with your actual API key:

```html
<!-- Find this line at the bottom of location.html -->
<script async defer
    src="https://maps.googleapis.com/maps/api/js?key=YOUR_GOOGLE_MAPS_API_KEY&callback=initMap">
</script>

<!-- Replace YOUR_GOOGLE_MAPS_API_KEY with your actual key -->
<script async defer
    src="https://maps.googleapis.com/maps/api/js?key=AIzaSyAbCdEfGhIjKlMnOpQrStUvWxYz1234567&callback=initMap">
</script>
```

### 3. Install Python Dependencies (if using GPS hardware)

For GPS hardware support, install these optional packages:

```bash
# For gpsd (GPS daemon)
pip install gpsd-py3

# For serial GPS (NMEA format)
pip install pyserial pynmea2
```

**Note:** If GPS hardware is not available, the system will automatically fall back to IP-based geolocation.

### 4. GPS Hardware Setup (Optional)

If you have GPS hardware connected to your board:

#### For USB GPS:
- GPS will typically appear as `/dev/ttyUSB0` or `/dev/ttyUSB1`
- No additional configuration needed (code auto-detects)

#### For UART GPS:
- GPS will appear as `/dev/ttyAMA0` or `/dev/serial0`
- May need to enable UART in board settings

#### For gpsd daemon:
```bash
# Install gpsd
sudo apt-get install gpsd gpsd-clients

# Start gpsd with your GPS device
sudo gpsd /dev/ttyUSB0 -F /var/run/gpsd.sock

# Test with
cgps -s
```

### 5. Access the Location Tracker

Once your Flask server is running:

1. Navigate to: `http://YOUR_BOARD_IP:5000/location`
2. The map will load and start showing your location
3. Location updates automatically every 5 seconds

## Location Detection Methods

The system tries multiple methods in order:

### Priority 1: GPS Daemon (gpsd)
- Most accurate (5-10 meters)
- Requires GPS hardware + gpsd installed
- Best for outdoor tracking

### Priority 2: Serial GPS (NMEA)
- Very accurate (5-10 meters)
- Requires GPS hardware connected via serial/USB
- Direct reading from GPS module

### Priority 3: IP-based Geolocation
- Less accurate (city-level, ~5km)
- Fallback when no GPS hardware available
- Works anywhere with internet connection

## Usage

### Controls:
- **🎯 Center on Current Location** - Re-centers map on your current position
- **🔄 Refresh Location Now** - Forces immediate location update
- **← Back to Home** - Returns to main menu

### Information Displayed:
- **Latitude/Longitude** - Precise coordinates in decimal degrees
- **Accuracy** - Location accuracy in meters
- **Altitude** - Height above sea level (if GPS available)
- **Speed** - Current speed in km/h (if GPS available)
- **Last Update** - Timestamp of last location update
- **Update Count** - Number of successful location updates

## Map Features

- **Hybrid View** - Satellite imagery with street labels
- **Blue Marker** - Your current position
- **Blue Circle** - Accuracy radius (smaller = more accurate)
- **Map Controls** - Zoom, street view, fullscreen available

## Troubleshooting

### Map Shows Default Location (India Center)
- GPS hardware not detected
- Using IP-based geolocation fallback
- Check GPS hardware connection
- Verify GPS has clear sky view

### "GPS Error" Status
- GPS hardware not responding
- Install required Python packages
- Check device permissions (`/dev/ttyUSB*`)
- Ensure GPS has satellite fix (can take 30-60 seconds)

### Map Not Loading
- Check Google Maps API key is correct
- Verify Maps JavaScript API is enabled in Google Cloud Console
- Check browser console for errors
- Ensure internet connectivity

### Location Not Updating
- GPS may need clear view of sky for satellite fix
- First GPS fix can take 30-60 seconds (cold start)
- Check system status indicator
- Try "Refresh Location Now" button

## Security Notes

⚠️ **Important Security Considerations:**

1. **Protect your API Key:**
   - Restrict API key to your domain/IP in Google Cloud Console
   - Add HTTP referrer restrictions
   - Monitor API usage

2. **Network Security:**
   - Use HTTPS in production
   - Consider authentication for location access
   - Don't expose location tracker publicly without authorization

## Integration with Main System

The location tracker is integrated into your Edge Sight system:

- Access from main menu: `http://YOUR_IP:5000/location`
- REST API endpoint: `http://YOUR_IP:5000/location_data`
- JSON response format for integration with other systems

### API Response Example:
```json
{
  "latitude": 28.6139,
  "longitude": 77.2090,
  "accuracy": 8.5,
  "altitude": 216.0,
  "speed": 0.0,
  "timestamp": "2025-12-27T10:30:45.123456"
}
```

## Advanced Configuration

### Update Frequency
To change update interval, edit `location.html`:
```javascript
// Find this line (around line 360)
updateInterval = setInterval(fetchLocation, 5000); // 5000ms = 5 seconds

// Change to desired interval (in milliseconds)
updateInterval = setInterval(fetchLocation, 3000); // 3 seconds
updateInterval = setInterval(fetchLocation, 10000); // 10 seconds
```

### Default Map View
To change default zoom or map type, edit `location.html`:
```javascript
map = new google.maps.Map(document.getElementById('map'), {
    zoom: 15,              // Change this (1-20, higher = more zoomed in)
    center: defaultCenter,
    mapTypeId: 'hybrid',   // Options: 'roadmap', 'satellite', 'hybrid', 'terrain'
    // ...
});
```

## Support

For issues or questions:
1. Check GPS hardware connection and permissions
2. Verify Google Maps API key is valid and has Maps JavaScript API enabled
3. Check browser console for JavaScript errors
4. Review Flask server logs for Python errors

---

**Your location tracker is now ready to use! 🎉**

Navigate to `/location` to see your board's position in real-time on Google Maps.
